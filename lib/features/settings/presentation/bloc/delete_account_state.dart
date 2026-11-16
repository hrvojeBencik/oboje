import 'package:freezed_annotation/freezed_annotation.dart';

part 'delete_account_state.freezed.dart';

@freezed
sealed class DeleteAccountState with _$DeleteAccountState {
  /// Nothing in progress.
  const factory DeleteAccountState.idle() = DeleteAccountIdle;

  /// Syncing what can be synced, then deleting on the server.
  const factory DeleteAccountState.working() = DeleteAccountWorking;

  /// The server confirmed the deletion; `SessionCubit` takes the user back
  /// to the Welcome screen and wipes the local data.
  const factory DeleteAccountState.deleted() = DeleteAccountDeleted;

  /// The server could not be reached. Nothing was deleted or wiped.
  const factory DeleteAccountState.offline() = DeleteAccountOffline;

  /// The server refused or failed. Nothing was deleted or wiped.
  const factory DeleteAccountState.failed() = DeleteAccountFailed;
}
