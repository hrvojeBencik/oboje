import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/sync/sync_engine.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/domain/usecases/delete_account_use_case.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import 'delete_account_state.dart';

/// Permanently deletes the account. The confirmation (typing DELETE) is
/// the UI's job; [delete] is only called once the user has confirmed.
///
/// The local database is wiped by `SessionCubit` when the session ends,
/// which only happens after the server confirmed the deletion, so a
/// failed or offline attempt never loses local data.
@injectable
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(this._syncEngine, this._deleteAccount, this._session)
    : super(const DeleteAccountState.idle());

  final SyncEngine _syncEngine;
  final DeleteAccountUseCase _deleteAccount;
  final SessionCubit _session;

  /// Upper bound for the best-effort sync before deleting.
  static const Duration drainTimeout = Duration(seconds: 8);

  /// Deleting the account ends the session, which disposes the Settings screen and
  /// closes this cubit while the call is still awaited; the final state
  /// then has no screen to reach. Without this guard that late emit threw
  /// and was reported as a crash (Sentry OBOJE-5, OBOJE-7).
  @override
  void emit(DeleteAccountState state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> delete() async {
    if (state is DeleteAccountWorking) return;
    if (_session.isOffline) {
      emit(const DeleteAccountState.offline());
      return;
    }
    emit(const DeleteAccountState.working());
    try {
      // Give the partner the latest changes; failure here is not fatal.
      await _syncEngine.drain().timeout(drainTimeout);
    } catch (error) {
      debugPrint('DeleteAccountCubit: drain before deletion failed: $error');
    }
    _session.markUserInitiatedSignOut();
    try {
      await _deleteAccount();
      emit(const DeleteAccountState.deleted());
    } on AccountDeletionFailure catch (failure) {
      _session.cancelUserInitiatedSignOut();
      emit(
        failure.offline
            ? const DeleteAccountState.offline()
            : const DeleteAccountState.failed(),
      );
    } catch (error) {
      _session.cancelUserInitiatedSignOut();
      debugPrint('DeleteAccountCubit: deletion failed: $error');
      emit(const DeleteAccountState.failed());
    }
  }

  /// Back to idle after a failure message was shown.
  void reset() => emit(const DeleteAccountState.idle());
}
