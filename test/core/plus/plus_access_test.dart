import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/plus/plus_access.dart';
import 'package:twogether_app/core/plus/plus_feature.dart';
import 'package:twogether_app/core/plus/plus_status.dart';
import 'package:twogether_app/core/plus/store_entitlement.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';

class _MutableClock implements Clock {
  _MutableClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

void main() {
  final DateTime now = DateTime.utc(2026, 11, 18, 12);
  late CurrentPartnership partnership;
  late _MutableClock clock;
  late PlusAccess access;
  late StoreEntitlement store;

  void pair({DateTime? plusUntil}) => partnership.set(
    partnershipId: 'p1',
    userId: 'u1',
    partnerId: 'u2',
    currency: 'EUR',
    plusUntil: plusUntil,
  );

  setUp(() {
    partnership = CurrentPartnership();
    clock = _MutableClock(now);
    store = StoreEntitlement();
    access = PlusAccess(partnership, clock, store);
  });

  test('free by default: only the first goal is allowed', () {
    pair();
    expect(access.isPlus, isFalse);
    expect(access.status, const PlusStatus.inactive());
    expect(access.canAddPhotos, isFalse);
    expect(access.canUseBudgets, isFalse);
    expect(access.canSeeOverview, isFalse);
    expect(access.canUseWidgets, isFalse);
    expect(access.canUsePhoneCalendars, isFalse);
    expect(access.canChangeAppIcon, isFalse);
    expect(access.canCreateGoal(0), isTrue);
    expect(access.canCreateGoal(1), isFalse);
    expect(access.canCreateGoal(5), isFalse);
  });

  test('plus opens every gate and removes the goal limit', () {
    final DateTime until = now.add(const Duration(days: 30));
    pair(plusUntil: until);
    expect(access.isPlus, isTrue);
    expect(access.status, PlusStatus.active(until));
    for (final PlusFeature f in PlusFeature.values) {
      expect(access.allows(f, existingGoals: 9), isTrue, reason: f.name);
    }
    expect(access.canCreateGoal(3), isTrue);
  });

  test('an expired entitlement counts as free', () {
    pair(plusUntil: now.subtract(const Duration(seconds: 1)));
    expect(access.isPlus, isFalse);
    expect(access.allows(PlusFeature.photos), isFalse);
  });

  test('allows() maps each feature to its gate', () {
    pair();
    expect(access.allows(PlusFeature.goals, existingGoals: 0), isTrue);
    expect(access.allows(PlusFeature.goals, existingGoals: 1), isFalse);
    for (final PlusFeature f in PlusFeature.values.where(
      (PlusFeature f) => f != PlusFeature.goals,
    )) {
      expect(access.allows(f), isFalse, reason: f.name);
    }
  });

  test('follows the partnership and lapses with the clock', () async {
    pair();
    final List<bool> seen = <bool>[];
    final sub = access.watch().listen((PlusStatus s) => seen.add(s.isActive));
    await Future<void>.delayed(Duration.zero);
    expect(seen, <bool>[false]);

    pair(plusUntil: now.add(const Duration(days: 1)));
    await Future<void>.delayed(Duration.zero);
    expect(seen, <bool>[false, true]);

    clock.value = now.add(const Duration(days: 2));
    expect(access.isPlus, isFalse);
    await Future<void>.delayed(Duration.zero);
    expect(seen, <bool>[false, true, false]);

    partnership.clear();
    expect(access.isPlus, isFalse);
    await sub.cancel();
  });

  test('debug grant turns Plus on and off locally', () {
    pair();
    access.debugGrant = true;
    expect(access.isPlus, isTrue);
    expect(access.canAddPhotos, isTrue);
    access.debugGrant = false;
    expect(access.isPlus, isFalse);
  });

  group('store entitlement (buyer, before sync)', () {
    test('unlocks at once, then the partnership row takes over', () {
      pair();
      expect(access.isPlus, isFalse);
      final List<bool> seen = <bool>[];
      access.listenable.addListener(() => seen.add(access.isPlus));

      store.until = now.add(const Duration(days: 7));
      expect(access.isPlus, isTrue);
      expect(access.canUseBudgets, isTrue);
      expect(seen, <bool>[true]);

      // plus_until arrives later than the store's date: the later wins.
      final DateTime later = now.add(const Duration(days: 365));
      pair(plusUntil: later);
      expect(access.status, PlusStatus.active(later));
    });

    test('clearing it (sign-out) locks again', () {
      pair();
      store.until = now.add(const Duration(days: 7));
      expect(access.isPlus, isTrue);
      store.until = null;
      expect(access.isPlus, isFalse);
    });

    test('an expired store date does not unlock', () {
      pair();
      store.until = now.subtract(const Duration(days: 1));
      expect(access.isPlus, isFalse);
    });
  });
}
