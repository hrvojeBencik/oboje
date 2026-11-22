import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/auth/data/sign_in_nonce.dart';

void main() {
  test('the hashed nonce is the sha256 of the raw one', () {
    final SignInNonce nonce = SignInNonce.generate();
    expect(nonce.raw.length, 32);
    expect(nonce.hashed, sha256.convert(utf8.encode(nonce.raw)).toString());
  });

  test('every nonce is new', () {
    expect(SignInNonce.generate().raw, isNot(SignInNonce.generate().raw));
  });
}
