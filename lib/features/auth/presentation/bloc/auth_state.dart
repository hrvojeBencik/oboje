import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

/// Which entry point is currently in flight, for [AuthState.submitting].
enum AuthMethod { apple, google, email }

/// UI state for [AuthCubit]. Navigation away from the auth screens is not
/// driven from here: [SessionCubit] reacts to [AuthRepository.authState]
/// once a sign-in actually succeeds.
@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.idle() = AuthIdle;
  const factory AuthState.submitting(AuthMethod method) = AuthSubmitting;
  const factory AuthState.failure(String message) = AuthFailureState;
  const factory AuthState.resetEmailSent() = AuthResetEmailSent;
}
