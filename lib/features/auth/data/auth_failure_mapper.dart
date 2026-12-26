import 'dart:async' show TimeoutException;
import 'dart:io' show IOException;

import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/repositories/auth_repository.dart';

/// Turns anything a sign-in attempt can throw into an [AuthFailure] with a
/// short [AuthFailure.reason] for analytics.
///
/// Only readable provider texts (Google, Supabase) become
/// [AuthFailure.message]. A raw network or platform exception can contain
/// backend details like a hostname, so it gets a `null` message and the
/// screen shows a localized one instead.
AuthFailure toAuthFailure(Object error) => switch (error) {
  AuthFailure() => error,
  SignInWithAppleAuthorizationException(
    code: AuthorizationErrorCode.canceled,
  ) =>
    const AuthFailure('cancelled', cancelled: true),
  // Apple's text is technical ("AuthorizationError error 1000"), and iOS has
  // already explained the usual case, a phone with no Apple Account.
  SignInWithAppleAuthorizationException() => AuthFailure(
    null,
    reason: 'apple_${error.code.name}',
  ),
  GoogleSignInException(code: GoogleSignInExceptionCode.canceled) =>
    const AuthFailure('cancelled', cancelled: true),
  GoogleSignInException() => AuthFailure(
    error.description ?? 'Google sign-in failed',
    reason: 'google_${error.code.name}',
  ),
  // Must stay above AuthException, which it extends: its message is the raw
  // network error.
  AuthRetryableFetchException() => const AuthFailure(null, reason: 'network'),
  AuthException() => AuthFailure(
    error.message,
    reason: 'supabase_${error.code ?? error.statusCode ?? 'unknown'}',
  ),
  PlatformException() => AuthFailure(null, reason: 'platform_${error.code}'),
  IOException() ||
  TimeoutException() => const AuthFailure(null, reason: 'network'),
  _ => const AuthFailure(null, reason: 'unexpected'),
};
