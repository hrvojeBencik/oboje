import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/config/app_logger.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show PartnershipStatus;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/sync/lifecycle_sync.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../attachments/data/attachment_uploader.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../calendar/data/reminder_scheduler.dart';
import '../../../finance/data/purchase_to_expense_bridge.dart';
import '../../../finance/data/recurring_materializer.dart';
import '../../../pairing/domain/entities/partnership.dart';
import '../../../pairing/domain/repositories/partnership_repository.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../domain/local_data_policy.dart';
import 'session_state.dart';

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

  /// Manually re-attempts the remote reads, e.g. from `SplashScreen`'s
  /// "Retry" button while [offline] is `true`. No-op when signed out.
  void retry() {
    final AuthUser? user = _currentUser;
    if (user == null) return;
    _cancelRetryTimer();
    unawaited(_probeRemote(user));
  }

  Future<void> _onAuthChanged(AuthUser? user) async {
    await _profileSub?.cancel();
    _profileSub = null;
    await _partnershipSub?.cancel();
    _partnershipSub = null;
    _unwatchPartnerProfile();
    _cancelRemoteTimeoutTimer();
    _cancelRetryTimer();
    _currentUser = user;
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
      final int pending = userInitiated
          ? 0
          : await _db.outboxDao.pendingCount();
      if (shouldWipeOnSessionEnd(
        userInitiated: userInitiated,
        pendingChanges: pending,
      )) {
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
      _safeEmit(const SessionState.signedOut());
      return;
    }

    _userInitiatedSignOut = false;
    await _claimLocalData(user);
    if (_currentUser?.id != user.id) return;

    _remoteAnswered = false;
    await _emitLocalState(user);
    _startRemoteTimeoutTimer(user);
    _subscribeProfile(user);
  }

  /// Makes sure the local database holds only [user]'s data before anything
  /// reads from it or syncs it: data retained from another account (kept
  /// after an expired session) is wiped, and [user] is recorded as owner.
  Future<void> _claimLocalData(AuthUser user) async {
    final String? owner = await _db.syncStateDao.ownerUserId();
    if (shouldWipeForSignIn(ownerUserId: owner, signedInUserId: user.id)) {
      await _stopSync();
      _currentPartnership.clear();
      await _db.clearAll();
    }
    if (owner != user.id) await _db.syncStateDao.setOwnerUserId(user.id);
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
    _handlePartnership(
      user,
      partnershipRow == null ? null : _toPartnership(partnershipRow),
    );
  }

  /// Drift decodes `DateTimeColumn`s back from their stored epoch as local
  /// `DateTime`s (see `PartnershipDao`/`app_database.g.dart`), whereas
  /// every remote-derived [Partnership] (`RemoteJson.toPartnershipRow`,
  /// `SupabasePartnershipRepository._toEntity`) carries UTC ones. `.toUtc()`
  /// here keeps a locally-derived [Partnership] `==`-equal to the
  /// remote-derived one for the same row (same instant either way; this
  /// only normalizes representation), so a later identical remote emission
  /// doesn't look like a change.
  Partnership _toPartnership(PartnershipRow row) => Partnership(
    id: row.id,
    user1Id: row.user1Id,
    user2Id: row.user2Id,
    inviteCode: row.inviteCode,
    inviteExpiresAt: row.inviteExpiresAt.toUtc(),
    status: row.status,
    currency: row.currency,
    connectedAt: row.connectedAt?.toUtc(),
    archivedAt: row.archivedAt?.toUtc(),
  );

  void _handleProfile(AuthUser user, Profile? profile) {
    if (_currentUser?.id != user.id) return;
    _onRemoteAnswered();

    if (profile == null || profile.displayName.isEmpty) {
      _partnershipSub?.cancel();
      _partnershipSub = null;
      _safeEmit(SessionState.needsProfile(user));
      return;
    }

    _partnershipSub ??= _partnershipRepository.watchCurrent().listen(
      (partnership) => _handlePartnership(user, partnership),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('SessionCubit: partnership stream error: $error');
      },
    );
  }

  void _handlePartnership(AuthUser user, Partnership? partnership) {
    if (_currentUser?.id != user.id) return;

    final bool isActive =
        partnership != null && partnership.status == PartnershipStatus.active;
    if (!isActive) {
      _unwatchPartnerProfile();
      unawaited(_stopSync());
      _currentPartnership.clear();
      final Partnership? pending =
          partnership != null && partnership.status == PartnershipStatus.pending
          ? partnership
          : null;
      _safeEmit(SessionState.needsPartner(user, pending));
      return;
    }

    final String partnerId = partnership.user1Id == user.id
        ? partnership.user2Id!
        : partnership.user1Id;
    _currentPartnership.set(
      partnershipId: partnership.id,
      userId: user.id,
      partnerId: partnerId,
      currency: partnership.currency,
      user1Id: partnership.user1Id,
      plusUntil: partnership.plusUntil,
    );
    _watchPartnerProfile(partnerId);
    if (_syncedPartnershipId != partnership.id) {
      _syncedPartnershipId = partnership.id;
      unawaited(_syncEngine.start(partnership.id));
      _attachmentUploader.start();
      _lifecycleSync.start();
      _reminderScheduler.start();
      if (!_recurringHookRegistered) {
        _recurringHookRegistered = true;
        _lifecycleSync.addResumeHook(_recurringMaterializer.run);
      }
      if (!_reminderHookRegistered) {
        _reminderHookRegistered = true;
        _lifecycleSync.addResumeHook(_reminderScheduler.reschedule);
      }
    }
    unawaited(_recurringMaterializer.run());
    _safeEmit(SessionState.ready(user, partnership));
  }

  /// Keeps [partnerId]'s profile mirrored into Drift for as long as the
  /// partnership is active. `profiles` is not part of `SyncEngine`, so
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
      if (state is SessionLoading) {
        // First launch on this device: nothing mirrored locally and the
        // network never answered in time.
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
