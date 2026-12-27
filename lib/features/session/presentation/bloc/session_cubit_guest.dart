part of 'session_cubit.dart';

/// The guest space half of [SessionCubit]: starting, resuming and erasing it,
/// and moving it into an account's space on sign-in (`docs/adr/0007`). The
/// guest marker in Drift is the source of truth, so an app restart at any
/// point takes the same path again.
extension _GuestSession on SessionCubit {
  Future<void> _startGuest() async {
    final SessionState current = state;
    if (current is! SessionSignedOut || !current.canStartGuest) return;
    await _guest.start(currency: _defaultCurrency());
    Analytics.track(AnalyticsEvent.guestStarted);
    await _enterGuestSpace();
  }

  /// Enters the guest space if the local data is one; false if it is not.
  /// Starts no sync, realtime or anything else that talks to the server.
  Future<bool> _enterGuestSpace() async {
    final GuestSpace? space = await _guest.current();
    if (space == null) return false;
    // Signed in meanwhile: that path takes over.
    if (_currentUser != null || _guestRunning) return true;
    _guestRunning = true;
    final Partnership partnership = space.partnership;
    _currentPartnership.set(
      partnershipId: partnership.id,
      userId: space.user.id,
      partnerId: null,
      currency: partnership.currency,
      user1Id: partnership.user1Id,
      monthlyBudgetCents: partnership.monthlyBudgetCents,
      isGuest: true,
    );
    _startLocalServices();
    unawaited(_recurringMaterializer.run());
    _setOffline(false);
    _safeEmit(SessionState.ready(space.user, partnership));
    return true;
  }

  Future<void> _leaveGuestSpace() async {
    if (!_guestRunning) return;
    _guestRunning = false;
    _lifecycleSync.stop();
    _currentPartnership.clear();
    await _reminderScheduler.stop();
  }

  Future<void> _eraseGuest() async {
    if (_currentUser != null || !_guestRunning) return;
    await _leaveGuestSpace();
    await _removePhoneCopies(signOut: true);
    await _guest.deletePhotos();
    unawaited(_exports.pruneTempExports());
    await _db.clearAll();
    Analytics.track(AnalyticsEvent.guestErased);
    _safeEmit(const SessionState.signedOut());
  }

  void _resetAdoption() {
    _guestTarget = null;
    _guestAnswer = null;
    _createdSpaceNow = false;
    _adoptionFailed = false;
  }

  Future<void> _cancelGuestSignIn() async {
    if (!_signingInFromGuest) return;
    try {
      await _authRepository.signOut();
    } catch (error) {
      // The session on this phone ends without the server too.
      debugPrint('SessionCubit: cancelling the sign-in failed: $error');
    }
  }

  /// The profile answered, but the space or the move may still hang when the
  /// network goes: the splash then offers "Retry" and "Cancel".
  void _startGuestMoveTimer(AuthUser user) {
    if (!_signingInFromGuest) return;
    _cancelRemoteTimeoutTimer();
    _remoteTimeoutTimer = Timer(SessionCubit.remoteTimeout, () {
      if (_currentUser?.id != user.id || !_signingInFromGuest) return;
      if (state is SessionGuestData || state is SessionOffline) return;
      _safeEmit(SessionState.offline(user));
      _setOffline(true);
      _scheduleRetry(user);
    });
  }

  void _retryAdoption(AuthUser user) {
    final Partnership? target = _guestTarget;
    if (!_adoptionFailed || target == null) return;
    _adoptionFailed = false;
    _enqueuePartnership(user, target, fromRemote: true);
  }

  Future<void> _resolveGuestData({required bool bring}) async {
    final SessionState current = state;
    if (current is! SessionGuestData) return;
    _guestAnswer = (
      bring: bring,
      spaceId: current.partnership.id,
      moneyStays: current.moneyStays,
    );
    _safeEmit(SessionState.settingUp(current.user));
    _startGuestMoveTimer(current.user);
    _enqueuePartnership(
      current.user,
      _guestTarget ?? current.partnership,
      fromRemote: true,
    );
    await _partnershipTurn;
  }

  /// Deals with a guest space before [user]'s space [target] is opened and
  /// synced. Returns the space to continue with ([target], possibly with the
  /// guest's monthly budget), or `null` to stop here: waiting for the server
  /// or for the user's answer, or moving the data failed.
  Future<Partnership?> _settleGuestSpace(
    AuthUser user,
    Partnership target, {
    required bool fromRemote,
  }) async {
    final GuestSpace? guest = await _guest.current();
    if (guest == null) return target;
    // Only the server can tell what the account already holds.
    if (!fromRemote || _currentUser?.id != user.id) return null;
    _guestTarget = target;
    _adoptionFailed = false;
    bool stillWanted() => _currentUser?.id == user.id;
    try {
      final bool hasData = await _guest.hasData();
      final bool sameCurrency = target.currency == guest.partnership.currency;
      final bool moneyStays = !sameCurrency && await _guest.hasMoney();

      final SessionState waiting = state;
      if (waiting is SessionGuestData &&
          waiting.user.id == user.id &&
          waiting.partnership.id == target.id) {
        _safeEmit(SessionState.guestData(user, target, moneyStays: moneyStays));
        return null;
      }

      // Facts, not only the flag: the app may have been closed between
      // creating the space and moving the data.
      final bool isNew =
          target.isSolo &&
          (_createdSpaceNow || await _guest.isRemoteSpaceEmpty(target.id));
      if (!stillWanted()) return null;

      // Only for what was asked: the account may have joined another space, or
      // its currency may have changed, before a retry.
      final given = _guestAnswer;
      final bool? answer =
          given != null &&
              given.spaceId == target.id &&
              given.moneyStays == moneyStays
          ? given.bring
          : null;
      if (hasData && answer == null && (!isNew || moneyStays)) {
        _safeEmit(SessionState.guestData(user, target, moneyStays: moneyStays));
        return null;
      }

      // First, while a retry still finds the guest space.
      final int? budget = guest.partnership.monthlyBudgetCents;
      Partnership settled = target;
      if (isNew &&
          sameCurrency &&
          budget != null &&
          target.monthlyBudgetCents == null) {
        settled = await _copyMonthlyBudget(target, budget);
        if (!stillWanted()) return null;
      }

      final bool bring = hasData && (answer ?? true);
      if (bring) {
        if (!await _guest.adopt(user, target, stillWanted: stillWanted)) {
          return null;
        }
      } else {
        await _removePhoneCopies(signOut: true);
        if (!stillWanted()) return null;
        await _guest.deletePhotos();
        if (!await _guest.discard(stillWanted: stillWanted)) return null;
        await _db.syncStateDao.setOwnerUserId(user.id);
      }
      _signingInFromGuest = false;
      _cancelRemoteTimeoutTimer();
      Analytics.track(
        AnalyticsEvent.guestConverted,
        props: <String, Object?>{
          'account': isNew ? 'new' : 'existing',
          'data': !hasData ? 'none' : (bring ? 'brought' : 'left'),
        },
      );
      return settled;
    } catch (error) {
      debugPrint('SessionCubit: moving the guest space failed: $error');
      if (!stillWanted()) return null;
      _adoptionFailed = true;
      _safeEmit(SessionState.offline(user));
      _setOffline(true);
      _scheduleRetry(user);
      return null;
    }
  }

  /// Throws when the server was not reached, for the whole move to be tried
  /// again; goes on without the budget when the server refuses it.
  Future<Partnership> _copyMonthlyBudget(Partnership target, int cents) async {
    try {
      await _partnershipRepository
          .setMonthlyBudget(cents)
          .timeout(SessionCubit.remoteTimeout);
      return target.copyWith(monthlyBudgetCents: cents);
    } on PairingFailure catch (error) {
      if (error.code == 'offline') rethrow;
      debugPrint('SessionCubit: the monthly budget was refused: $error');
      return target;
    }
  }
}
