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
    const Object error = SignInWithAppleAuthorizationException(
      code: AuthorizationErrorCode.unknown,
      message: 'Error 1000',
    );
    final AuthFailure failure = toAuthFailure(error);
    expect(failure.message, 'Error 1000');
    expect(failure.reason, 'apple_unknown');
    expect(failure.cancelled, isFalse);
  });

  test('a dismissed Apple or Google sheet is a cancellation', () {
    const Object apple = SignInWithAppleAuthorizationException(
      code: AuthorizationErrorCode.canceled,
      message: '',
    );
    const Object google = GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled,
    );
    expect(toAuthFailure(apple).cancelled, isTrue);
    expect(toAuthFailure(google).cancelled, isTrue);
  });

  test('a Supabase rejection is named by its code, then its status', () {
    const Object coded = AuthException('No', statusCode: '400', code: 'bad_jwt');
    const Object plain = AuthException('No', statusCode: '400');
    expect(toAuthFailure(coded).reason, 'supabase_bad_jwt');
    expect(toAuthFailure(plain).reason, 'supabase_400');
  });

  test('network and platform errors never expose their raw text', () {
    final Map<Object, String> reasons = <Object, String>{
      AuthRetryableFetchException(message: 'host'): 'network',
      const SocketException('host'): 'network',
      PlatformException(code: 'busy', message: 'host'): 'platform_busy',
      StateError('host'): 'unexpected',
    };
    reasons.forEach((Object error, String reason) {
      final AuthFailure failure = toAuthFailure(error);
      expect(failure.message, isNull);
      expect(failure.reason, reason);
    });
  });
}
