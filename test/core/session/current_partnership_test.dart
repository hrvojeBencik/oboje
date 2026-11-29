import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/session/current_partnership.dart';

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
    expect(current.isUser1, isFalse);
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
    // user1Id wasn't supplied.
    expect(current.isUser1, isFalse);
  });

  test('isUser1 is true when userId matches the supplied user1Id', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );

    expect(current.isUser1, isTrue);
  });

  test('isUser1 is false when userId does not match user1Id', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u2',
      partnerId: 'u1',
      currency: 'EUR',
      user1Id: 'u1',
    );

    expect(current.isUser1, isFalse);
  });

  test('clear resets every field and marks it inactive', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );

    current.clear();

    expect(current.isActive, isFalse);
    expect(current.partnershipId, isNull);
    expect(current.userId, isNull);
    expect(current.partnerId, isNull);
    expect(current.currency, isNull);
    expect(current.isUser1, isFalse);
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

  test('authorKind resolves me, partner and an unknown former partner', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );

    expect(current.authorKind('u1'), AuthorKind.me);
    expect(current.authorKind('u2'), AuthorKind.partner);
    expect(current.authorKind('deleted-user'), AuthorKind.former);
    expect(current.authorKind(null), AuthorKind.former);
  });

  test('authorKind never matches anything when no partnership is active', () {
    expect(current.authorKind('u1'), AuthorKind.former);
    expect(current.authorKind(null), AuthorKind.former);
  });

  test('a space without a partner is solo, and a partner joining notifies', () {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: null,
      currency: 'EUR',
      user1Id: 'u1',
    );

    expect(current.isActive, isTrue);
    expect(current.isSolo, isTrue);
    expect(current.partnerId, isNull);
    expect(current.isUser1, isTrue);
    expect(current.authorKind('u1'), AuthorKind.me);
    expect(current.authorKind(null), AuthorKind.former);
    expect(current.authorKind('someone'), AuthorKind.former);

    int notified = 0;
    current.partnerIdListenable.addListener(() => notified++);
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );

    expect(current.isSolo, isFalse);
    expect(notified, 1);
  });

  test('without a partnership nothing is solo', () {
    expect(current.isSolo, isFalse);
  });
}
