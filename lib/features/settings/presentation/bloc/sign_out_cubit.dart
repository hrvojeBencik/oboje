import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../auth/domain/usecases/sign_out_use_case.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import 'sign_out_state.dart';

/// Manual sign-out. Signing out wipes the local database, including the
/// outbox, so this first makes one attempt to sync everything; if changes
/// are still pending afterwards it asks the user to confirm (with the
/// count) before discarding them.
@injectable
class SignOutCubit extends Cubit<SignOutState> {
  SignOutCubit(this._syncEngine, this._db, this._signOut, this._session)
    : super(const SignOutState.idle());

  final SyncEngine _syncEngine;
  final AppDatabase _db;
  final SignOutUseCase _signOut;
  final SessionCubit _session;

  /// Upper bound for the pre-sign-out sync attempt, so signing out while
  /// offline does not hang. `static` so tests can read it.
  static const Duration drainTimeout = Duration(seconds: 8);

  /// Signing out ends the session, which disposes the Settings screen and
  /// closes this cubit while the call is still awaited; the final state
  /// then has no screen to reach. Without this guard that late emit threw
  /// and was reported as a crash (Sentry OBOJE-5, OBOJE-7).
  @override
  void emit(SignOutState state) {
    if (!isClosed) super.emit(state);
  }

  /// Drains the outbox once, then signs out, or emits
  /// [SignOutState.needsConfirmation] if changes are still pending.
  Future<void> requestSignOut() async {
    if (state is SignOutWorking) return;
    emit(const SignOutState.working());
    try {
      await _syncEngine.drain().timeout(drainTimeout);
    } catch (error) {
      // A failed or timed-out sync attempt just means changes stay pending; the count
      // below decides what happens next.
      debugPrint('SignOutCubit: drain before sign-out failed: $error');
    }
    final int pending = await _db.outboxDao.pendingCount();
    if (pending > 0) {
      emit(SignOutState.needsConfirmation(pending));
      return;
    }
    await _performSignOut();
  }

  /// The user accepted losing the unsynced changes.
  Future<void> confirm() async {
    if (state is! SignOutNeedsConfirmation) return;
    emit(const SignOutState.working());
    await _performSignOut();
  }

  /// The user chose to stay signed in.
  void cancel() => emit(const SignOutState.idle());

  Future<void> _performSignOut() async {
    _session.markUserInitiatedSignOut();
    try {
      await _signOut();
      emit(const SignOutState.idle());
    } catch (error) {
      _session.cancelUserInitiatedSignOut();
      debugPrint('SignOutCubit: sign-out failed: $error');
      emit(const SignOutState.failed());
    }
  }
}
