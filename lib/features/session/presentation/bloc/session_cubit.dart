import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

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
import 'session_state.dart';

/// Decides which screen the app is showing and drives [SyncEngine]'s,
/// [AttachmentUploader]'s and [ReminderScheduler]'s lifecycle (the latter
/// two always alongside the former) from three streams:
/// [AuthRepository.authState], [ProfileRepository.watchMine] and
/// [PartnershipRepository.watchCurrent].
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

  bool _started = false;
  bool _recurringHookRegistered = false;
  bool _reminderHookRegistered = false;
  AuthUser? _currentUser;

  /// The partnership id [SyncEngine.start] was last called with, or `null`
  /// if it is not currently running. Guards against calling `start` again
  /// for the same id when the partnership stream re-emits the same row.
  String? _syncedPartnershipId;

  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<Profile?>? _profileSub;
  StreamSubscription<Partnership?>? _partnershipSub;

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

  Future<void> _onAuthChanged(AuthUser? user) async {
    await _profileSub?.cancel();
    _profileSub = null;
    await _partnershipSub?.cancel();
    _partnershipSub = null;
    _currentUser = user;

    if (user == null) {
      _syncedPartnershipId = null;
      _currentPartnership.clear();
      _lifecycleSync.stop();
      await _syncEngine.stop();
      await _attachmentUploader.stop();
      await _reminderScheduler.stop();
      await _db.clearAll();
      emit(const SessionState.signedOut());
      return;
    }

    _profileSub = _profileRepository.watchMine().listen(
      (profile) => _handleProfile(user, profile),
    );
  }

  void _handleProfile(AuthUser user, Profile? profile) {
    if (_currentUser?.id != user.id) return;

    if (profile == null || profile.displayName.isEmpty) {
      _partnershipSub?.cancel();
      _partnershipSub = null;
      emit(SessionState.needsProfile(user));
      return;
    }

    _partnershipSub ??= _partnershipRepository.watchCurrent().listen(
      (partnership) => _handlePartnership(user, partnership),
    );
  }

  void _handlePartnership(AuthUser user, Partnership? partnership) {
    if (_currentUser?.id != user.id) return;

    final bool isActive =
        partnership != null && partnership.status == PartnershipStatus.active;
    if (!isActive) {
      unawaited(_stopSync());
      _currentPartnership.clear();
      final Partnership? pending =
          partnership != null && partnership.status == PartnershipStatus.pending
          ? partnership
          : null;
      emit(SessionState.needsPartner(user, pending));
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
    );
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
    emit(SessionState.ready(user, partnership));
  }

  Future<void> _stopSync() async {
    if (_syncedPartnershipId == null) return;
    _syncedPartnershipId = null;
    _lifecycleSync.stop();
    await _syncEngine.stop();
    await _attachmentUploader.stop();
    await _reminderScheduler.stop();
  }

  @override
  Future<void> close() async {
    await _authSub?.cancel();
    await _profileSub?.cancel();
    await _partnershipSub?.cancel();
    await _purchaseToExpenseBridge.close();
    return super.close();
  }
}
