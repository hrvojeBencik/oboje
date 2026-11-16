import 'package:freezed_annotation/freezed_annotation.dart';

part 'sign_out_state.freezed.dart';

@freezed
sealed class SignOutState with _$SignOutState {
  /// Nothing in progress.
  const factory SignOutState.idle() = SignOutIdle;

  /// Draining the outbox / signing out.
  const factory SignOutState.working() = SignOutWorking;

  /// [pendingCount] changes are still unsynced after a sync attempt; the
  /// user must confirm before they are discarded.
  const factory SignOutState.needsConfirmation(int pendingCount) =
      SignOutNeedsConfirmation;

  /// Signing out failed; the user is still signed in.
  const factory SignOutState.failed() = SignOutFailed;
}
