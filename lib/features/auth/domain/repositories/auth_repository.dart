import '../entities/auth_user.dart';

/// Thrown by [AuthRepository] methods on any sign-in/out failure.
///
/// [cancelled] is true when the user dismissed a native sign-in sheet
/// (Apple/Google) rather than the provider rejecting the attempt; callers
/// treat that as a silent return to [AuthState.idle] rather than a
/// user-facing error.
///
/// [message] is `null` for a generic/network failure (a raw
/// `ClientException`/`SocketException` etc. that reached the repository) so
/// that never surfaces backend details like a hostname to the user; the UI
/// falls back to [AppLocalizations.genericError] in that case. It is always
/// non-null for a provider-reported failure (Apple/Google/Supabase Auth),
/// whose text is safe and meaningful to show as-is.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.cancelled = false});

  final String? message;
  final bool cancelled;

  @override
  String toString() => 'AuthFailure($message, cancelled: $cancelled)';
}

/// Contract for authentication against the backend. Implemented by
/// [SupabaseAuthRepository](../../data/repositories/supabase_auth_repository.dart)
/// in M2; tests may provide a fake.
abstract class AuthRepository {
  /// Emits the current user on listen, then every subsequent change.
  Stream<AuthUser?> get authState;

  AuthUser? get currentUser;

  Future<void> signInWithApple();

  Future<void> signInWithGoogle();

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
