import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:twogether_app/features/finance/domain/materialize_recurring.dart';

RecurringRule _rule({
  String id = 'r1',
  required DateTime nextRunOn,
  required Frequency frequency,
  bool isActive = true,
}) {
  return RecurringRule(
    id: id,
    amount: 5000,
    type: TransactionType.expense,
    paidBy: Payer.shared,
    frequency: frequency,
    nextRunOn: nextRunOn,
    isActive: isActive,
  );
}

void main() {
  group('materializeRecurring', () {
    test('weekly: a single due occurrence advances by 7 days', () {
      final rule = _rule(
        nextRunOn: DateTime(2026, 1, 1),
        frequency: Frequency.weekly,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 1, 1));

      expect(runs, hasLength(1));
      expect(runs.single.occurrences, [DateTime(2026, 1, 1)]);
      expect(runs.single.nextRunOn, DateTime(2026, 1, 8));
    });

    test('weekly: multiple missed runs are all returned', () {
      final rule = _rule(
        nextRunOn: DateTime(2026, 1, 1),
        frequency: Frequency.weekly,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 1, 22));

      expect(runs.single.occurrences, [
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 8),
        DateTime(2026, 1, 15),
        DateTime(2026, 1, 22),
      ]);
      expect(runs.single.nextRunOn, DateTime(2026, 1, 29));
    });

    test('yearly: advances by whole years', () {
      final rule = _rule(
        nextRunOn: DateTime(2024, 6, 15),
        frequency: Frequency.yearly,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 7, 1));

      expect(runs.single.occurrences, [
        DateTime(2024, 6, 15),
        DateTime(2025, 6, 15),
        DateTime(2026, 6, 15),
      ]);
      expect(runs.single.nextRunOn, DateTime(2027, 6, 15));
    });

    test('monthly: a rule missed for 3 months yields 3 occurrences, clamped '
        'to each month\'s length without drifting off the anchor day '
        '(31 Jan -> 28 Feb -> 31 Mar)', () {
      final rule = _rule(
        nextRunOn: DateTime(2026, 1, 31),
        frequency: Frequency.monthly,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 3, 31));

      expect(runs.single.occurrences, [
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
      ]);
      // Anchored back to day 31, clamped to April's 30 days.
      expect(runs.single.nextRunOn, DateTime(2026, 4, 30));
    });

    test('monthly: a single due occurrence with no clamping needed', () {
      final rule = _rule(
        nextRunOn: DateTime(2026, 3, 15),
        frequency: Frequency.monthly,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 3, 15));

      expect(runs.single.occurrences, [DateTime(2026, 3, 15)]);
      expect(runs.single.nextRunOn, DateTime(2026, 4, 15));
    });

    test('inactive rules are ignored even when overdue', () {
      final rule = _rule(
        nextRunOn: DateTime(2026, 1, 1),
        frequency: Frequency.weekly,
        isActive: false,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 3, 1));

      expect(runs, isEmpty);
    });

    test('rules not yet due are ignored', () {
      final rule = _rule(
        nextRunOn: DateTime(2026, 5, 1),
        frequency: Frequency.weekly,
      );

      final runs = materializeRecurring([rule], DateTime(2026, 3, 1));

      expect(runs, isEmpty);
    });

    test('multiple rules are each materialized independently', () {
      final due = _rule(
        id: 'due',
        nextRunOn: DateTime(2026, 1, 1),
        frequency: Frequency.weekly,
      );
      final notDue = _rule(
        id: 'not-due',
        nextRunOn: DateTime(2026, 5, 1),
        frequency: Frequency.weekly,
      );

      final runs = materializeRecurring([due, notDue], DateTime(2026, 1, 1));

      expect(runs, hasLength(1));
      expect(runs.single.rule.id, 'due');
    });

    test('every produced date is local midnight, not UTC', () {
      for (final frequency in Frequency.values) {
        final runs = materializeRecurring([
          _rule(nextRunOn: DateTime(2026, 1, 31), frequency: frequency),
        ], DateTime(2026, 4, 1));
        for (final d in [...runs.single.occurrences, runs.single.nextRunOn]) {
          expect(d.isUtc, isFalse, reason: '$frequency $d');
          expect((d.hour, d.minute, d.second), (0, 0, 0));
        }
      }
    });

    test('a UTC-midnight rule date is read by its own calendar day', () {
      final runs = materializeRecurring([
        _rule(
          nextRunOn: DateTime.utc(2026, 3, 5),
          frequency: Frequency.monthly,
        ),
      ], DateTime(2026, 3, 5));

      expect(runs.single.occurrences, [DateTime(2026, 3, 5)]);
    });

    test('weekly steps are whole calendar days across a DST change', () {
      // 2026-03-29 is the EU spring-forward date; 7 days must land on the
      // 5th at midnight, not 23:00 or 01:00.
      final runs = materializeRecurring([
        _rule(nextRunOn: DateTime(2026, 3, 1), frequency: Frequency.weekly),
      ], DateTime(2026, 4, 5));

      expect(runs.single.occurrences.last, DateTime(2026, 4, 5));
      expect(runs.single.nextRunOn, DateTime(2026, 4, 12));
    });

    test(
      'monthly clamps to 29 Feb in a leap year and returns to the anchor',
      () {
        final runs = materializeRecurring([
          _rule(nextRunOn: DateTime(2028, 1, 31), frequency: Frequency.monthly),
        ], DateTime(2028, 3, 31));

        expect(runs.single.occurrences, [
          DateTime(2028, 1, 31),
          DateTime(2028, 2, 29),
          DateTime(2028, 3, 31),
        ]);
      },
    );

    test('yearly on 29 Feb clamps to 28 Feb and returns to 29 Feb', () {
      final runs = materializeRecurring([
        _rule(nextRunOn: DateTime(2024, 2, 29), frequency: Frequency.yearly),
      ], DateTime(2028, 3, 1));

      expect(runs.single.occurrences, [
        DateTime(2024, 2, 29),
        DateTime(2025, 2, 28),
        DateTime(2026, 2, 28),
        DateTime(2027, 2, 28),
        DateTime(2028, 2, 29),
      ]);
      expect(runs.single.nextRunOn, DateTime(2029, 2, 28));
    });
  });
}
