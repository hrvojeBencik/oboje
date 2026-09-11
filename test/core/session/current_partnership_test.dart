import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/session/current_partnership.dart';

void main() {
  late CurrentPartnership current;

  setUp(() {
    current = CurrentPartnership();
  });

  test('starts inactive with every field null', () {
    expect(current.isActive, isFalse);
    expect(current.partnershipId, isNull);
    expect(current.userId, isNull);
    expect(current.partnerId, isNull);
    expect(current.currency, isNull);
  });

  test('set populates every field and marks it active', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );

    expect(current.isActive, isTrue);
    expect(current.partnershipId, 'p1');
    expect(current.userId, 'u1');
    expect(current.partnerId, 'u2');
    expect(current.currency, 'EUR');
  });

  test('clear resets every field and marks it inactive', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );

    current.clear();

    expect(current.isActive, isFalse);
    expect(current.partnershipId, isNull);
    expect(current.userId, isNull);
    expect(current.partnerId, isNull);
    expect(current.currency, isNull);
  });

  test('requirePartnershipId returns the id once set', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );

    expect(current.requirePartnershipId(), 'p1');
  });

  test('requirePartnershipId throws StateError when inactive', () {
    expect(
      current.requirePartnershipId,
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'no active partnership',
        ),
      ),
    );
  });
}
