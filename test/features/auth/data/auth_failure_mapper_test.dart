import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:oboje_app/features/auth/data/auth_failure_mapper.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('Apple errors keep their text and name the code', () {
    final AuthFailure failure = toAuthFailure(
      const SignInWithAppleAuthorizationException(
        code: AuthorizationErrorCode.unknown,
        message: 'Error 1000',
      ),
    );
    expect(failure.message, 'Error 1000');
    expect(failure.reason, 'apple_unknown');
    expect(failure.cancelled, isFalse);
  });

  test('a dismissed Apple or Google sheet is a cancellation', () {
    expect(
      toAuthFailure(
        const SignInWithAppleAuthorizationException(
          code: AuthorizationErrorCode.canceled,
          message: '',
        ),
      ).cancelled,
      isTrue,
    );
    expect(
      toAuthFailure(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      ).cancelled,
      isTrue,
    );
  });

  test('a Supabase rejection is named by its code, then its status', () {
    expect(
      toAuthFailure(
        const AuthException('Nope', statusCode: '400', code: 'bad_jwt'),
      ).reason,
      'supabase_bad_jwt',
    );
    expect(
      toAuthFailure(const AuthException('Nope', statusCode: '400')).reason,
      'supabase_400',
    );
  });

  test('network and platform errors never expose their raw text', () {
    for (final (Object error, String reason) in <(Object, String)>[
      (AuthRetryableFetchException(message: 'host x.supabase.co'), 'network'),
      (const SocketException('host x.supabase.co'), 'network'),
      (PlatformException(code: 'not_ready', message: 'x'), 'platform_not_ready'),
      (StateError('x'), 'unexpected'),
    ]) {
      final AuthFailure failure = toAuthFailure(error);
      expect(failure.message, isNull);
      expect(failure.reason, reason);
    }
  });
}
