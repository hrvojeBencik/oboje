import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/config/app_logger.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show PartnershipStatus;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/sync/lifecycle_sync.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/util/currency_catalogue.dart';
import '../../../attachments/data/attachment_uploader.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../calendar/data/phone_sync/phone_calendar_sync_service.dart';
import '../../../calendar/data/reminder_scheduler.dart';
import '../../../finance/data/export_transactions_service.dart';
import '../../../finance/data/purchase_to_expense_bridge.dart';
import '../../../finance/data/recurring_materializer.dart';
import '../../../pairing/domain/entities/partnership.dart';
import '../../../pairing/domain/repositories/partnership_repository.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../data/guest_space_service.dart';
import '../../data/partnership_from_row.dart';
import '../../domain/local_data_policy.dart';
import 'session_state.dart';

part 'session_cubit_guest.dart';

/// Decides which screen the app is showing and drives [SyncEngine]'s,
/// [AttachmentUploader]'s and [ReminderScheduler]'s lifecycle (the latter
/// two always alongside the former).
///
/// Local-first: on sign-in, the landing state is derived immediately from
/// the mirrored profile/partnership rows in Drift (via [PartnershipDao]),
/// with no network wait. [AuthRepository.authState],
/// [ProfileRepository.watchMine] and [PartnershipRepository.watchCurrent]
/// are then subscribed exactly as before and take over the state as they
/// answer — each repository mirrors what it reads back into Drift, so the
/// next cold start (or an offline period) can derive from those rows
/// again. If no remote read answers within [remoteTimeout], the
/// local-derived state (or, on a first launch with nothing mirrored yet,
/// [SessionState.offline]) is kept, [offline] switches to `true`, and a
/// read is retried every [retryInterval] until one succeeds or [retry] is
/// called manually.
///
/// Everyone lives in a space: the solo space (a `pending` partnership with
/// one member) every user starts in, or the one shared with a partner. A
/// signed-in user with a profile and no space gets a solo one created
/// automatically; [SessionState.ready] covers both ([SessionReady.isSolo]).
/// When the partnership changes to another one (joined someone else's
/// space, left a partner) the partnership-scoped local data is discarded
/// and pulled again for the new one.
///
/// Without an account there is the guest space ([startGuest]): `ready` with a
/// guest user, nothing synced. Signing in from it moves it into the account's
/// space first (see `session_cubit_guest.dart`).
///
/// A singleton (there is exactly one session): [start] is called once from
/// `main.dart`, right after `configureDependencies()`; [SessionNavigator]
/// only reads [state] / listens to changes, it never starts this cubit.
@lazySingleton
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this._authRepository,
    this._profileRepository,
    this._partnershipRepository,
    this._syncEngine,
    this._db,
    this._currentPartnership,
    this._attachmentUploader,
    this._lifecycleSync,
    this._recurringMaterializer,
    this._purchaseToExpenseBridge,
    this._reminderScheduler,
    this._phoneCalendarSync,
    this._exports,
    this._guest,
  ) : super(const SessionState.loading());

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  final PartnershipRepository _partnershipRepository;
  final SyncEngine _syncEngine;
  final AppDatabase _db;
  final CurrentPartnership _currentPartnership;
  final AttachmentUploader _attachmentUploader;
  final LifecycleSync _lifecycleSync;
  final RecurringMaterializer _recurringMaterializer;
  final PurchaseToExpenseBridge _purchaseToExpenseBridge;
  final ReminderScheduler _reminderScheduler;
  final PhoneCalendarSyncService _phoneCalendarSync;
  final ExportTransactionsService _exports;
  final GuestSpaceService _guest;

  /// How long a sign-out or a change of space waits for Oboje's copies to
  /// be removed from the phone calendar before wiping anyway.
  static Duration phoneCleanupTimeout = const Duration(seconds: 5);

  /// How long to wait for a remote profile/partnership read to answer
  /// before falling back to (or staying on) the state derived from Drift.
  /// `static` so tests can shorten it — production code never overrides
  /// this default.
  static Duration remoteTimeout = const Duration(seconds: 8);

  /// How often to retry the remote read while [offline] is `true`.
  /// `static` for the same reason as [remoteTimeout].
  static Duration retryInterval = const Duration(seconds: 15);

  bool _started = false;
  bool _recurringHookRegistered = false;
  bool _reminderHookRegistered = false;
  AuthUser? _currentUser;
  bool _remoteAnswered = false;
  bool _isOffline = false;
  bool _userInitiatedSignOut = false;

  /// Whether [_authSub] has delivered anything yet.
  bool _authKnown = false;

  /// The guest space's runtime (schedulers, [CurrentPartnership]) is on.
  bool _guestRunning = false;
  Future<void>? _guestStart;

  /// While signing in from a guest space: the account's space as last seen,
  /// the answer to [SessionState.guestData] and what it was about, whether this sign-in created
  /// the space, and whether moving the data failed and must be retried.
  Partnership? _guestTarget;
  ({bool bring, String spaceId, bool moneyStays})? _guestAnswer;
  bool _createdSpaceNow = false;
  bool _signingInFromGuest = false;
  bool _adoptionFailed = false;

  /// Runs partnership updates one after the other: handling one awaits the
  /// local database and may restart sync.
  Future<void> _partnershipTurn = Future<void>.value();

  /// The remote partnership read answered that the user has no space yet,
  /// and none has been created.
  bool _noSpace = false;
  bool _creatingSpace = false;

  /// A solo space was just created in this session: show the invite step
  /// before Home, until [completeInviteStep].
  bool _inviteStepPending = false;
  Partnership? _lastPartnership;

  /// The partnership id [SyncEngine.start] was last called with, or `null`
  /// if it is not currently running. Guards against calling `start` again
  /// for the same id when the partnership stream re-emits the same row.
  String? _syncedPartnershipId;

  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<Profile?>? _profileSub;
  StreamSubscription<Partnership?>? _partnershipSub;

  /// Live partner profile (see [_watchPartnerProfile]), and whose it is.
  StreamSubscription<Profile?>? _partnerProfileSub;
  String? _watchedPartnerId;
  Timer? _remoteTimeoutTimer;
  Timer? _retryTimer;

  final StreamController<bool> _offlineController =
      StreamController<bool>.broadcast();

  /// `true` while the most recent remote profile/partnership attempt has
  /// failed or timed out and nothing more recent has succeeded yet.
  /// `SplashScreen` uses this (together with [SessionState.offline]) to
  /// show its "can't reach the server" message; `HomeShellScreen` combines
  /// it with `SyncEngine.status` for [AppSyncStatusBar](
  /// ../../../../shared/widgets/app_sync_status_bar.dart)'s offline
  /// variant.
  ///
  /// Replays [isOffline] to every new subscriber first, same reasoning as
  /// `SyncEngine.status`'s doc comment: a listener mounted after the fact
  /// still sees the right value instead of stalling on `initialData`.
  Stream<bool> get offline async* {
    yield _isOffline;
    yield* _offlineController.stream;
  }

  /// [offline]'s current value, without subscribing to the stream.
  bool get isOffline => _isOffline;

  /// Subscribes to [AuthRepository.authState]. Idempotent: a second call
  /// does nothing.
  void start() {
    if (_started) return;
    _started = true;
    // Harmless with no active partnership: nothing can emit
    // `ItemPurchased` (the event it listens for) until one exists.
    _purchaseToExpenseBridge.start();
    _authSub = _authRepository.authState.listen(_onAuthChanged);
  }

  /// Declares that the next end of session is the user's own, confirmed
  /// sign-out (see `SignOutCubit`), so the local database, including any
  /// unsynced changes, may be wiped. Without this, a session that ends
  /// never discards pending changes. Consumed by the next sign-out.
  void markUserInitiatedSignOut() => _userInitiatedSignOut = true;

  /// Withdraws [markUserInitiatedSignOut], e.g. when sign-out failed.
  void cancelUserInitiatedSignOut() => _userInitiatedSignOut = false;

  /// Re-reads the profile via [ProfileRepository.getMine] and re-runs the
  /// same derivation [ProfileRepository.watchMine]'s subscription uses.
  /// Called by `ProfileSetupScreen` right after a successful save, so the
  /// user moves on immediately rather than waiting on [watchMine] (which
  /// depends on Supabase Realtime being configured for `profiles` and
  /// delivering the update promptly).
  Future<void> refreshProfile() async {
    final AuthUser? user = _currentUser;
    if (user == null) return;
    final Profile? profile = await _profileRepository.getMine();
    _handleProfile(user, profile);
  }

  /// Starts using Oboje without an account. Only from a `signedOut` that
  /// allows it; calls while one is running start one space.
  Future<void> startGuest() =>
      _guestStart ??= _startGuest().whenComplete(() => _guestStart = null);

  /// Deletes the guest space from this phone and returns to `signedOut`.
  Future<void> eraseGuest() => _eraseGuest();

  /// Answers [SessionState.guestData]: [bring] the guest space along into the
  /// account's space, or leave it behind (it is deleted). No-op in any other
  /// state.
  Future<void> resolveGuestData({required bool bring}) =>
      _resolveGuestData(bring: bring);

  /// Whether the user signed in from a guest space that has not been moved
  /// yet, so [cancelGuestSignIn] can take them back to it.
  bool get canCancelGuestSignIn => _signingInFromGuest;

  /// Signs out again and returns to the guest space, which is untouched: the
  /// wrong account, or no network to finish with.
  Future<void> cancelGuestSignIn() => _cancelGuestSignIn();

  /// Manually re-attempts the remote reads, e.g. from `SplashScreen`'s
  /// "Retry" button while [offline] is `true`. No-op when signed out.
  void retry() {
    final AuthUser? user = _currentUser;
    if (user == null) return;
    _cancelRetryTimer();
    unawaited(_probeRemote(user));
  }

  Future<void> _onAuthChanged(AuthUser? user) async {
    // Auth says "signed out" more than once; the first time did the work.
    final bool repeated = user == null && _authKnown && _currentUser == null;
    _authKnown = true;
    if (repeated) return;
    if (user?.id != _currentUser?.id) _resetAdoption();

    await _profileSub?.cancel();
    _profileSub = null;
    await _partnershipSub?.cancel();
    _partnershipSub = null;
    _unwatchPartnerProfile();
    _cancelRemoteTimeoutTimer();
    _cancelRetryTimer();
    _currentUser = user;
    _signingInFromGuest = false;
    _noSpace = false;
    _inviteStepPending = false;
    _lastPartnership = null;
    // Supabase user id only (no email or name); cleared on sign-out.
    if (user == null) {
      AppLogger.clearUser();
    } else {
      AppLogger.setUser(user.id);
    }

    if (user == null) {
      _syncedPartnershipId = null;
      _currentPartnership.clear();
      _lifecycleSync.stop();
      await _syncEngine.stop();
      await _attachmentUploader.stop();
      await _reminderScheduler.stop();
      final bool userInitiated = _userInitiatedSignOut;
      _userInitiatedSignOut = false;
      // A guest space is never wiped here: the app was restarted, or the
      // session ended before the data was moved into the account.
      if (await _enterGuestSpace()) return;
      final int pending = userInitiated
          ? 0
          : await _db.outboxDao.pendingCount();
      final bool wipe = shouldWipeOnSessionEnd(
        userInitiated: userInitiated,
        pendingChanges: pending,
      );
      if (wipe) {
        await _removePhoneCopies(signOut: true);
        unawaited(_exports.pruneTempExports());
        await _db.clearAll();
      } else {
        // Session expired with changes not yet synced: keep the local
        // data (and the owner record) so signing in again as the same user
        // continues and syncs it. A different user signing in wipes it
        // first (see below).
        debugPrint(
          'SessionCubit: session ended with $pending unsynced change(s); '
          'keeping local data.',
        );
      }
      _setOffline(false);
      _safeEmit(SessionState.signedOut(canStartGuest: wipe));
      return;
    }

    _userInitiatedSignOut = false;
    final bool fromGuest = await _claimLocalData(user);
    if (_currentUser?.id != user.id) return;

    _signingInFromGuest = fromGuest;
    _remoteAnswered = false;
    if (fromGuest && state is! SessionGuestData) {
      _safeEmit(SessionState.settingUp(user));
    }
    await _emitLocalState(user);
    _startRemoteTimeoutTimer(user);
    _subscribeProfile(user);
  }

  /// Makes sure the local database holds only [user]'s data before anything
  /// reads from it or syncs it: data retained from another account (kept
  /// after an expired session) is wiped, and [user] is recorded as owner.
  ///
  /// A guest space is kept as it is (returning `true`): it is moved into the
  /// account's space once that is known.
  Future<bool> _claimLocalData(AuthUser user) async {
    await _guestStart;
    if (await _db.syncStateDao.guestUserId() != null) {
      await _leaveGuestSpace();
      return true;
    }
    final String? owner = await _db.syncStateDao.ownerUserId();
    if (shouldWipeForSignIn(ownerUserId: owner, signedInUserId: user.id)) {
      await _stopSync();
      _currentPartnership.clear();
      await _removePhoneCopies(signOut: true);
      unawaited(_exports.pruneTempExports());
      await _db.clearAll();
    }
    if (owner != user.id) await _db.syncStateDao.setOwnerUserId(user.id);
    return false;
  }

  void _subscribeProfile(AuthUser user) {
    _profileSub = _profileRepository.watchMine().listen(
      (profile) => _handleProfile(user, profile),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('SessionCubit: profile stream error: $error');
      },
    );
  }

  /// Reads the mirrored profile and current partnership from Drift and
  /// emits the state they imply, without waiting on the network. Leaves
  /// [state] untouched (i.e. `loading`) when no profile has been mirrored
  /// locally yet — that only happens on a device's very first launch, or
  /// right after sign-in before any Drift mirroring has ever happened.
  Future<void> _emitLocalState(AuthUser user) async {
    final ProfileRow? profileRow = await _db.partnershipDao.getProfile(user.id);
    if (_currentUser?.id != user.id) return;
    if (profileRow == null) return;

    if (profileRow.displayName.isEmpty) {
      _safeEmit(SessionState.needsProfile(user));
      return;
    }

    final PartnershipRow? partnershipRow = await _db.partnershipDao
        .watchActiveForUser(user.id)
        .first;
    if (_currentUser?.id != user.id) return;
    // Nothing mirrored yet: the remote answer decides whether the user
    // already has a space or needs a new one.
    if (partnershipRow == null) return;
    _enqueuePartnership(
      user,
      partnershipFromRow(partnershipRow),
      fromRemote: false,
    );
  }

  void _handleProfile(AuthUser user, Profile? profile) {
    if (_currentUser?.id != user.id) return;
    _onRemoteAnswered();
    if (profile != null && profile.displayName.isNotEmpty) {
      _startGuestMoveTimer(user);
    }

    if (profile == null || profile.displayName.isEmpty) {
      _partnershipSub?.cancel();
      _partnershipSub = null;
      _safeEmit(SessionState.needsProfile(user));
      return;
    }

    _partnershipSub ??= _partnershipRepository.watchCurrent().listen(
      (partnership) => _enqueuePartnership(user, partnership, fromRemote: true),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('SessionCubit: partnership stream error: $error');
      },
    );
    _retryAdoption(user);
  }

  void _enqueuePartnership(
    AuthUser user,
    Partnership? partnership, {
    required bool fromRemote,
  }) {
    _partnershipTurn = _partnershipTurn
        .then(
          (_) => _handlePartnership(user, partnership, fromRemote: fromRemote),
        )
        .catchError((Object error, StackTrace stackTrace) {
          debugPrint('SessionCubit: partnership handling failed: $error');
        });
  }

  /// [fromRemote] is false for the state derived from Drift at start-up:
  /// only the server can tell that the user really has no space.
  Future<void> _handlePartnership(
    AuthUser user,
    Partnership? partnership, {
    required bool fromRemote,
  }) async {
    if (_currentUser?.id != user.id) return;

    if (partnership == null ||
        partnership.status == PartnershipStatus.archived) {
      await _leaveSpace();
      _lastPartnership = null;
      _guestTarget = null;
      if (!fromRemote) return;
      _noSpace = true;
      _safeEmit(SessionState.settingUp(user));
      await _createSoloSpace(user);
      return;
    }
    _noSpace = false;

    final Partnership? settled = await _settleGuestSpace(
      user,
      partnership,
      fromRemote: fromRemote,
    );
    if (settled == null || _currentUser?.id != user.id) return;
    partnership = settled;

    final String? partnerId = partnership.user1Id == user.id
        ? partnership.user2Id
        : partnership.user1Id;

    // Another partnership than the one the local rows and pull timestamps
    // belong to: drop them, the new one is pulled from the start. Also
    // catches a switch that happened while the app was closed.
    if (_syncedPartnershipId != null &&
        _syncedPartnershipId != partnership.id) {
      await _stopSync();
    }
    final String? storedId = await _db.syncStateDao.syncedPartnershipId();
    if (_currentUser?.id != user.id) return;
    if (storedId != null && storedId != partnership.id) {
      await _stopSync();
      _currentPartnership.clear();
      await _removePhoneCopies(signOut: false);
      unawaited(_exports.pruneTempExports());
      await _db.clearPartnershipData();
    }
    if (storedId != partnership.id) {
      await _db.syncStateDao.setSyncedPartnershipId(partnership.id);
    }
    if (_currentUser?.id != user.id) return;

    _currentPartnership.set(
      partnershipId: partnership.id,
      userId: user.id,
      partnerId: partnerId,
      currency: partnership.currency,
      user1Id: partnership.user1Id,
      plusUntil: partnership.plusUntil,
      monthlyBudgetCents: partnership.monthlyBudgetCents,
    );
    if (partnerId == null) {
      _unwatchPartnerProfile();
    } else {
      _watchPartnerProfile(partnerId);
    }
    if (_syncedPartnershipId != partnership.id) {
      _syncedPartnershipId = partnership.id;
      unawaited(_syncEngine.start(partnership.id));
      _attachmentUploader.start();
      _startLocalServices();
    }
    unawaited(_recurringMaterializer.run());

    final Partnership? last = _lastPartnership;
    _lastPartnership = partnership;
    if (last != null &&
        last.id == partnership.id &&
        last.isSolo &&
        !partnership.isSolo) {
      // The partner joined the code this user shared.
      Analytics.track(
        AnalyticsEvent.pairingConnected,
        props: const <String, Object?>{'role': 'inviter'},
      );
    }
    if (!partnership.isSolo) _inviteStepPending = false;
    _safeEmit(
      _inviteStepPending
          ? SessionState.invite(user, partnership)
          : SessionState.ready(user, partnership),
    );
  }

  /// The services that work on the local database, with or without sync.
  void _startLocalServices() {
    if (!_recurringHookRegistered) {
      _recurringHookRegistered = true;
      _lifecycleSync.addResumeHook(_recurringMaterializer.run);
    }
    if (!_reminderHookRegistered) {
      _reminderHookRegistered = true;
      _lifecycleSync.addResumeHook(_reminderScheduler.reschedule);
    }
    _lifecycleSync.start();
    _reminderScheduler.start();
  }

  /// Ends the first-run invite step and moves on to Home. No-op in any
  /// other state.
  void completeInviteStep() {
    _inviteStepPending = false;
    final SessionState current = state;
    if (current is SessionInvite) {
      _safeEmit(SessionState.ready(current.user, current.partnership));
    }
  }

  /// The user has no space (a partner left, or the user is new): stop
  /// working on the previous one.
  Future<void> _leaveSpace() async {
    _unwatchPartnerProfile();
    await _stopSync();
    _currentPartnership.clear();
  }

  /// Creates the solo space every user starts in. The partnership stream
  /// delivers it; `already_has_partnership` means one exists already (it was
  /// only not seen yet) and is not a failure.
  Future<void> _createSoloSpace(AuthUser user) async {
    if (_creatingSpace) return;
    _creatingSpace = true;
    _inviteStepPending = true;
    try {
      // A guest keeps their currency.
      final GuestSpace? guest = await _guest.current();
      _createdSpaceNow = true;
      await _partnershipRepository.create(
        currency: guest?.partnership.currency ?? _defaultCurrency(),
      );
      Analytics.track(AnalyticsEvent.soloStarted);
    } on PairingFailure catch (e) {
      _createdSpaceNow = false;
      _inviteStepPending = false;
      if (e.code != 'already_has_partnership') _onCreateFailed(user);
    } on Object {
      _createdSpaceNow = false;
      _inviteStepPending = false;
      _onCreateFailed(user);
    } finally {
      _creatingSpace = false;
    }
  }

  void _onCreateFailed(AuthUser user) {
    if (_currentUser?.id != user.id) return;
    if (state is SessionSettingUp) _safeEmit(SessionState.offline(user));
    _setOffline(true);
    _scheduleRetry(user);
  }

  /// The currency of the device's region, euro where it is unknown. Either
  /// partner can change it in Settings.
  String _defaultCurrency() =>
      currencyForRegion(PlatformDispatcher.instance.locale.countryCode) ??
      'EUR';

  /// Keeps [partnerId]'s profile mirrored into Drift for as long as the
  /// partnership is shared. `profiles` is not part of `SyncEngine`, so
  /// without this the partner's name only reached the local database when
  /// Settings happened to fetch it, and Home, Finance and the widgets
  /// showed "Former partner" right after pairing until a restart.
  void _watchPartnerProfile(String partnerId) {
    if (_watchedPartnerId == partnerId && _partnerProfileSub != null) return;
    _unwatchPartnerProfile();
    _watchedPartnerId = partnerId;
    _partnerProfileSub = _profileRepository
        .watchUser(partnerId)
        .listen(
          null,
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('SessionCubit: partner profile stream error: $error');
          },
        );
  }

  void _unwatchPartnerProfile() {
    unawaited(_partnerProfileSub?.cancel());
    _partnerProfileSub = null;
    _watchedPartnerId = null;
  }

  /// Removes Oboje's copies from the phone calendar while the links that
  /// find them still exist (the wipe that follows deletes them). Time-
  /// limited, never throws: a sign-out must not hang on the phone.
  Future<void> _removePhoneCopies({required bool signOut}) async {
    try {
      await _phoneCalendarSync
          .removeAll(signOut: signOut)
          .timeout(phoneCleanupTimeout);
    } catch (error) {
      debugPrint('SessionCubit: removing phone calendar copies failed: $error');
    }
  }

  Future<void> _stopSync() async {
    if (_syncedPartnershipId == null) return;
    _syncedPartnershipId = null;
    _lifecycleSync.stop();
    await _syncEngine.stop();
    await _attachmentUploader.stop();
    await _reminderScheduler.stop();
  }

  /// Marks the current remote attempt a success: cancels the timeout and
  /// any running retry loop and clears [offline]. Only called from genuine
  /// remote stream events ([_handleProfile]), never from the local-first
  /// derivation in [_emitLocalState].
  void _onRemoteAnswered() {
    _remoteAnswered = true;
    _cancelRemoteTimeoutTimer();
    _cancelRetryTimer();
    _setOffline(false);
  }

  void _startRemoteTimeoutTimer(AuthUser user) {
    _remoteTimeoutTimer = Timer(remoteTimeout, () {
      if (_remoteAnswered || _currentUser?.id != user.id) return;
      if (state is SessionLoading || state is SessionSettingUp) {
        // First launch on this device (or a guest signing in): nothing
        // mirrored locally and the network never answered in time.
        _safeEmit(SessionState.offline(user));
      }
      _setOffline(true);
      _scheduleRetry(user);
    });
  }

  void _scheduleRetry(AuthUser user) {
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(retryInterval, (_) {
      unawaited(_probeRemote(user));
    });
  }

  /// One-shot remote re-check used by both the periodic retry loop and the
  /// manual [retry] call: re-reads the profile and feeds the result
  /// through the same path a live [ProfileRepository.watchMine] emission
  /// would.
  Future<void> _probeRemote(AuthUser user) async {
    if (_currentUser?.id != user.id) return;
    try {
      final Profile? profile = await _profileRepository.getMine();
      if (_currentUser?.id != user.id) return;
      _handleProfile(user, profile);
      if (_noSpace) unawaited(_createSoloSpace(user));
    } catch (error, stackTrace) {
      debugPrint('SessionCubit: retry probe failed: $error\n$stackTrace');
      if (_currentUser?.id != user.id) return;
      _setOffline(true);
      if (_retryTimer == null || !_retryTimer!.isActive) {
        _scheduleRetry(user);
      }
    }
  }

  void _cancelRemoteTimeoutTimer() {
    _remoteTimeoutTimer?.cancel();
    _remoteTimeoutTimer = null;
  }

  void _cancelRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _setOffline(bool value) {
    if (_isOffline == value) return;
    _isOffline = value;
    if (!_offlineController.isClosed) _offlineController.add(value);
  }

  void _safeEmit(SessionState newState) {
    if (!isClosed) emit(newState);
  }

  @override
  Future<void> close() async {
    _cancelRemoteTimeoutTimer();
    _cancelRetryTimer();
    await _authSub?.cancel();
    await _profileSub?.cancel();
    await _partnershipSub?.cancel();
    await _partnerProfileSub?.cancel();
    await _purchaseToExpenseBridge.close();
    await _offlineController.close();
    return super.close();
  }
}
