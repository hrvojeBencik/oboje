import '../entities/auth_user.dart';

/// Thrown by [AuthRepository] methods on any sign-in/out failure.
///
/// [cancelled] is true when the user dismissed a native sign-in sheet
/// (Apple/Google) rather than the provider rejecting the attempt; callers
/// treat that as a silent return to [AuthState.idle] rather than a
/// user-facing error.
///
/// [message] is `null` for an Apple, generic or network failure (a raw
/// `ClientException`/`SocketException` etc. that reached the repository) so
/// that never surfaces backend details like a hostname to the user; the UI
/// falls back to [AppLocalizations.genericError] in that case. It is always
/// non-null for a provider-reported failure (Google/Supabase Auth),
/// whose text is safe and meaningful to show as-is.
///
/// [reason] is a short stable code (`apple_unknown`, `supabase_401`,
/// `network`) for analytics only. It never holds free text or user data.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.cancelled = false, this.reason});

  final String? message;
  final bool cancelled;
  final String? reason;

  @override
  String toString() =>
      'AuthFailure($message, cancelled: $cancelled, reason: $reason)';
}

/// Thrown by [AuthRepository.deleteAccount] when the account was not
/// deleted. [offline] is true when the server could not be reached, so the
/// caller can ask the user to reconnect instead of showing a generic error.
class AccountDeletionFailure implements Exception {
  const AccountDeletionFailure({this.offline = false});

  final bool offline;

  @override
  String toString() => 'AccountDeletionFailure(offline: $offline)';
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

  /// Permanently deletes the signed-in user's account on the server, then
  /// drops the local session. Throws [AccountDeletionFailure] (and leaves
  /// the session untouched) if the server did not confirm the deletion.
  Future<void> deleteAccount();
}
