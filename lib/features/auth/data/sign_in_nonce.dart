import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

const String _charset =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';

/// A one-off value that ties an Apple or Google ID token to this sign-in.
/// The provider gets [hashed] and writes it into the token; Supabase gets
/// [raw], hashes it again and checks the two match.
class SignInNonce {
  const SignInNonce._(this.raw, this.hashed);

  factory SignInNonce.generate([int length = 32]) {
    final Random random = Random.secure();
    final String raw = List<String>.generate(
      length,
      (_) => _charset[random.nextInt(_charset.length)],
    ).join();
    return SignInNonce._(raw, sha256.convert(utf8.encode(raw)).toString());
  }

  final String raw;
  final String hashed;
}
