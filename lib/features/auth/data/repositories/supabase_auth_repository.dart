import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
// `supabase_flutter` re-exports its own `AuthUser` (an admin-API type from
// `package:supabase`), which collides with this feature's domain entity of
// the same name.
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../../core/config/app_config.dart';
import '../../../profile/data/avatar_storage.dart';
import '../../../push/data/push_registrar.dart';
import '../apple_auth_api.dart';
import '../sign_in_nonce.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// [AuthRepository] backed by Supabase Auth, with Apple, Google and
/// email/password sign-in. `test` uses
/// `FakeAuthRepository` instead (see `core/testing/fake_auth_repository.dart`).
@LazySingleton(as: AuthRepository, env: [Environment.prod])
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, this._push, this._apple, this._avatars);

  final SupabaseClient _client;
  final AppleAuthApi _apple;
  final PushRegistrar _push;
  final AvatarStorage _avatars;
  bool _googleInitialized = false;

  /// Google takes its nonce once, when it is set up, so one serves every
  /// Google sign-in in this app run. iOS always puts a nonce in the token,
  /// and Supabase rejects a token whose nonce it was not given.
  final SignInNonce _googleNonce = SignInNonce.generate();

  @override
  Stream<AuthUser?> get authState async* {
    yield currentUser;
    yield* _client.auth.onAuthStateChange.map(
      (AuthState state) => _toAuthUser(state.session?.user),
    );
  }

  @override
  AuthUser? get currentUser => _toAuthUser(_client.auth.currentUser);

  AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['full_name'] as String?,
      avatarUrl: _providerPhoto(user.userMetadata),
    );
  }

  /// The photo Google puts in the account (`picture`, or `avatar_url` as
  /// Supabase names it), asked at 512px instead of Google's default 96px.
  /// Apple and e-mail accounts have none.
  static String? _providerPhoto(Map<String, dynamic>? metadata) {
    final Object? url = metadata?['avatar_url'] ?? metadata?['picture'];
    if (url is! String || !url.startsWith('https://')) return null;
    return url.replaceFirst(RegExp(r'=s\d+-c$'), '=s512-c');
  }

  @override
  Future<void> signInWithApple() async {
    final SignInNonce nonce = SignInNonce.generate();
    try {
      final AuthorizationCredentialAppleID credential =
          await SignInWithApple.getAppleIDCredential(
            scopes: const [
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
            nonce: nonce.hashed,
          );
      final String? idToken = credential.identityToken;
      if (idToken == null) {
        throw const AuthFailure('Apple sign-in failed');
      }
      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: nonce.raw,
      );
      // Fire-and-forget: the server keeps Apple's refresh token so deleting
      // the account can revoke it. Never fails or delays sign-in.
      unawaited(
        storeAppleAuthorizationCode(_apple, credential.authorizationCode),
      );
      await _saveAppleDisplayName(credential);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const AuthFailure('cancelled', cancelled: true);
      }
      throw AuthFailure(e.message);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      // Anything else (e.g. a ClientException/SocketException from a
      // network failure) must never surface raw to the UI — it can
      // contain backend details like a hostname. Map to a generic
      // failure; the screen falls back to a localized message.
      throw const AuthFailure(null);
    }
  }

  /// Apple only returns the user's name on the very first authorization, so
  /// this must be captured then or it is lost for good.
  Future<void> _saveAppleDisplayName(
    AuthorizationCredentialAppleID credential,
  ) async {
    final String fullName = [
      credential.givenName,
      credential.familyName,
    ].whereType<String>().join(' ').trim();
    if (fullName.isEmpty) return;
    await _client.auth.updateUser(
      UserAttributes(data: {'full_name': fullName}),
    );
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: AppConfig.googleIosClientId,
      serverClientId: AppConfig.googleWebClientId,
      nonce: _googleNonce.hashed,
    );
    _googleInitialized = true;
  }

  @override
  Future<void> signInWithGoogle() async {
    if (!AppConfig.isGoogleConfigured) {
      throw const AuthFailure('Google sign-in is not configured');
    }
    try {
      await _ensureGoogleInitialized();
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure('Google sign-in failed');
      }
      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        nonce: _googleNonce.raw,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure('cancelled', cancelled: true);
      }
      throw AuthFailure(e.description ?? 'Google sign-in failed');
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(null);
    }
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure(null);
    }
  }

  @override
  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signUp(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure(null);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: AppConfig.oauthRedirect,
      );
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (_) {
      throw const AuthFailure(null);
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      // Storage objects can only be removed through the Storage API, and
      // only while the session still authorises it, so the photos go
      // first. Nothing else points at them, so a failure further down
      // leaves a profile without a photo at worst.
      await _avatars.deleteAll(_client.auth.currentUser!.id);
      await _client.rpc<void>('delete_account');
    } on StorageException catch (e) {
      debugPrint('SupabaseAuthRepository: avatar cleanup failed: ${e.error}');
      throw const AccountDeletionFailure();
    } on PostgrestException catch (e) {
      // The server answered and refused.
      debugPrint('SupabaseAuthRepository: delete_account failed: ${e.code}');
      throw const AccountDeletionFailure();
    } on AuthException {
      throw const AccountDeletionFailure();
    } catch (_) {
      // Anything else (socket, DNS, timeout, client exception) means the
      // request never got an answer.
      throw const AccountDeletionFailure(offline: true);
    }
    // The server erased the token rows with the account; drop the local one.
    await _push.dropLocalToken();
    // The server has deleted the user, so a global sign-out would be
    // rejected: end the session on this device only.
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // The account is gone either way; the stale token cannot refresh.
    }
    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
  }

  @override
  Future<void> signOut() async {
    // While the session can still authorise it: this phone stops getting
    // the partner's notifications for the account that is leaving.
    await _push.unregister();
    await _client.auth.signOut();
    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Sign-out must never fail because of the Google plugin.
      }
    }
  }
}
