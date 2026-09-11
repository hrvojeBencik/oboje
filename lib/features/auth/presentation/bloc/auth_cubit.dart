import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/send_password_reset_use_case.dart';
import '../../domain/usecases/sign_in_with_apple_use_case.dart';
import '../../domain/usecases/sign_in_with_email_use_case.dart';
import '../../domain/usecases/sign_in_with_google_use_case.dart';
import '../../domain/usecases/sign_out_use_case.dart';
import '../../domain/usecases/sign_up_with_email_use_case.dart';
import 'auth_state.dart';

/// Drives the Welcome/Email auth screens. Success does not emit a distinct
/// state: it returns to [AuthState.idle] and [SessionCubit] (Task 6) reacts
/// to [AuthRepository.authState] to move on.
@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._signInWithApple,
    this._signInWithGoogle,
    this._signInWithEmail,
    this._signUpWithEmail,
    this._sendPasswordReset,
    this._signOut,
  ) : super(const AuthState.idle());

  final SignInWithAppleUseCase _signInWithApple;
  final SignInWithGoogleUseCase _signInWithGoogle;
  final SignInWithEmailUseCase _signInWithEmail;
  final SignUpWithEmailUseCase _signUpWithEmail;
  final SendPasswordResetUseCase _sendPasswordReset;
  final SignOutUseCase _signOut;

  Future<void> signInWithApple() =>
      _run(AuthMethod.apple, _signInWithApple.call);

  Future<void> signInWithGoogle() =>
      _run(AuthMethod.google, _signInWithGoogle.call);

  Future<void> signInWithEmail(String email, String password) {
    final AuthErrorCode? error = _validate(email, password);
    if (error != null) {
      emit(AuthState.failure(error));
      return Future<void>.value();
    }
    return _run(
      AuthMethod.email,
      () => _signInWithEmail(email: email, password: password),
    );
  }

  Future<void> signUpWithEmail(String email, String password) {
    final AuthErrorCode? error = _validate(email, password);
    if (error != null) {
      emit(AuthState.failure(error));
      return Future<void>.value();
    }
    return _run(
      AuthMethod.email,
      () => _signUpWithEmail(email: email, password: password),
    );
  }

  Future<void> sendReset(String email) async {
    emit(const AuthState.submitting(AuthMethod.email));
    try {
      await _sendPasswordReset(email);
      emit(const AuthState.resetEmailSent());
    } on AuthFailure catch (e) {
      emit(AuthState.failure(AuthErrorCode.provider, message: e.message));
    } catch (_) {
      emit(const AuthState.failure(AuthErrorCode.provider, message: null));
    }
  }

  Future<void> signOut() => _signOut();

  Future<void> _run(AuthMethod method, Future<void> Function() action) async {
    emit(AuthState.submitting(method));
    try {
      await action();
      emit(const AuthState.idle());
    } on AuthFailure catch (e) {
      emit(
        e.cancelled
            ? const AuthState.idle()
            : AuthState.failure(AuthErrorCode.provider, message: e.message),
      );
    } catch (_) {
      // A repository is expected to only ever throw AuthFailure; this is a
      // last-resort guard so a stray exception (e.g. one that slipped past
      // the repository's own mapping) still never puts raw exception text
      // — which can contain backend details like a hostname — in front of
      // the user.
      emit(const AuthState.failure(AuthErrorCode.provider, message: null));
    }
  }

  AuthErrorCode? _validate(String email, String password) {
    if (!email.contains('@')) return AuthErrorCode.invalidEmail;
    if (password.length < 8) return AuthErrorCode.passwordTooShort;
    return null;
  }
}
