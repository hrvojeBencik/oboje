import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

/// In-memory [AuthRepository] for [Environment.test]: tests drive it via
/// [setUser] instead of a real Supabase session. `prod` uses
/// `SupabaseAuthRepository` instead (see
/// `features/auth/data/repositories/supabase_auth_repository.dart`).
@LazySingleton(as: AuthRepository, env: [Environment.test])
class FakeAuthRepository implements AuthRepository {
  AuthUser? _user;
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  /// The user any of the sign-in methods below settles on.
  static const AuthUser defaultUser = AuthUser(
    id: 'test-user',
    email: 'test@oboje.test',
  );

  /// Sets the signed-in user (or `null` to sign out) and notifies
  /// [authState] listeners.
  void setUser(AuthUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Stream<AuthUser?> get authState async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  /// Set by tests to make Apple and Google sign-in fail.
  AuthFailure? signInFailure;

  Future<void> _signInWithProvider() async {
    final AuthFailure? failure = signInFailure;
    if (failure != null) throw failure;
    setUser(defaultUser);
  }

  @override
  Future<void> signInWithApple() => _signInWithProvider();

  @override
  Future<void> signInWithGoogle() => _signInWithProvider();

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async => setUser(defaultUser);

  @override
  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async => setUser(defaultUser);

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async => setUser(null);

  /// Set by tests to make [deleteAccount] fail.
  AccountDeletionFailure? deleteFailure;

  @override
  Future<void> deleteAccount() async {
    final AccountDeletionFailure? failure = deleteFailure;
    if (failure != null) throw failure;
    setUser(null);
  }
}
