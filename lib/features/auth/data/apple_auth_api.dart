import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../core/config/app_logger.dart';

/// The `apple-auth` Edge Function was reached but refused or failed
/// (Apple rejected the token, secrets missing, function not deployed).
class AppleAuthRemoteException implements Exception {
  const AppleAuthRemoteException([this.status]);

  final int? status;

  @override
  String toString() => 'AppleAuthRemoteException($status)';
}

/// The request never got an answer (socket, DNS, timeout).
class AppleAuthNetworkException implements Exception {
  const AppleAuthNetworkException();

  @override
  String toString() => 'AppleAuthNetworkException';
}

/// Keeps Sign in with Apple revocable (App Store guideline 5.1.1(v)).
abstract class AppleAuthApi {
  /// Hands the native sign-in authorization code to the server, which
  /// exchanges and stores the refresh token.
  Future<void> store(String authorizationCode);

  /// Revokes the stored Apple token, if any. Throws
  /// [AppleAuthNetworkException] or [AppleAuthRemoteException].
  Future<void> revoke();
}

@LazySingleton(as: AppleAuthApi, env: [Environment.prod])
class SupabaseAppleAuthApi implements AppleAuthApi {
  SupabaseAppleAuthApi(this._client);

  final SupabaseClient _client;

  @override
  Future<void> store(String authorizationCode) => _invoke(<String, dynamic>{
    'action': 'store',
    'authorizationCode': authorizationCode,
  });

  @override
  Future<void> revoke() => _invoke(<String, dynamic>{'action': 'revoke'});

  Future<void> _invoke(Map<String, dynamic> body) async {
    try {
      await _client.functions
          .invoke('apple-auth', body: body)
          .timeout(const Duration(seconds: 20));
    } on FunctionException catch (e) {
      throw AppleAuthRemoteException(e.status);
    } catch (_) {
      throw const AppleAuthNetworkException();
    }
  }
}

/// [AppleAuthApi] for tests and the test environment: does nothing.
@LazySingleton(as: AppleAuthApi, env: [Environment.test])
class NoopAppleAuthApi implements AppleAuthApi {
  @override
  Future<void> store(String authorizationCode) async {}

  @override
  Future<void> revoke() async {}
}

/// Stores the Apple authorization code, retrying once. Never throws: a
/// failure only costs the later revoke, so it is logged (without the code)
/// and sign-in carries on.
Future<void> storeAppleAuthorizationCode(
  AppleAuthApi api,
  String? authorizationCode, {
  Duration retryDelay = const Duration(seconds: 2),
}) async {
  if (authorizationCode == null || authorizationCode.isEmpty) return;
  for (int attempt = 1; attempt <= 2; attempt++) {
    try {
      await api.store(authorizationCode);
      return;
    } catch (error) {
      if (attempt == 2) {
        AppLogger.warn(
          'apple-auth store failed',
          data: <String, Object?>{'error': error.runtimeType.toString()},
        );
        return;
      }
      await Future<void>.delayed(retryDelay);
    }
  }
}
