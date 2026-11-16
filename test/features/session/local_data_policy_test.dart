import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/session/domain/local_data_policy.dart';

void main() {
  group('shouldWipeOnSessionEnd', () {
    test('expiry with pending changes keeps the data', () {
      expect(
        shouldWipeOnSessionEnd(userInitiated: false, pendingChanges: 3),
        isFalse,
      );
    });
    test('expiry with an empty outbox wipes', () {
      expect(
        shouldWipeOnSessionEnd(userInitiated: false, pendingChanges: 0),
        isTrue,
      );
    });
    test('a confirmed user sign-out wipes even with pending changes', () {
      expect(
        shouldWipeOnSessionEnd(userInitiated: true, pendingChanges: 3),
        isTrue,
      );
    });
  });

  group('shouldWipeForSignIn', () {
    test('a different user wipes', () {
      expect(
        shouldWipeForSignIn(ownerUserId: 'a', signedInUserId: 'b'),
        isTrue,
      );
    });
    test('the same user keeps the data', () {
      expect(
        shouldWipeForSignIn(ownerUserId: 'a', signedInUserId: 'a'),
        isFalse,
      );
    });
    test('unknown (legacy) owner is adopted, not wiped', () {
      expect(
        shouldWipeForSignIn(ownerUserId: null, signedInUserId: 'a'),
        isFalse,
      );
    });
  });
}
