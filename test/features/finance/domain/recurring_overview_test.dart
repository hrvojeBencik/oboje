import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:oboje_app/features/finance/domain/recurring_overview.dart';

RecurringRule _rule(
  String id, {
  int amount = 1000,
  TransactionType type = TransactionType.expense,
  Frequency frequency = Frequency.monthly,
  DateTime? next,
  bool active = true,
  bool subscription = false,
}) => RecurringRule(
  id: id,
  amount: amount,
  type: type,
  paidBy: Payer.shared,
  frequency: frequency,
  nextRunOn: next ?? DateTime(2026, 12, 1),
  isActive: active,
  isSubscription: subscription,
);

void main() {
  group('monthlyEquivalent', () {
    test('weekly is 52 weeks over 12 months, yearly a twelfth', () {
      expect(monthlyEquivalent(_rule('m', amount: 1299)), 1299);
      expect(
        monthlyEquivalent(
          _rule('w', amount: 1200, frequency: Frequency.weekly),
        ),
        5200,
      );
      expect(
        monthlyEquivalent(
          _rule('y', amount: 11999, frequency: Frequency.yearly),
        ),
        1000,
      );
    });
  });

  group('buildRecurringOverview', () {
    test('sums active expenses per month; paused rules and income do not '
        'count', () {
      final RecurringOverview o = buildRecurringOverview([
        _rule('netflix', amount: 1299, subscription: true),
        _rule('rent', amount: 80000),
        _rule('paused', amount: 5000, active: false),
        _rule('salary', amount: 300000, type: TransactionType.income),
        _rule(
          'gym',
          amount: 36000,
          frequency: Frequency.yearly,
          subscription: true,
        ),
      ]);

      expect(o.monthlySpend, 1299 + 80000 + 3000);
      expect(o.subscriptionsMonthly, 1299 + 3000);
      expect(o.subscriptionCount, 2);
    });

    test('sections come in order Subscriptions, Bills, Income and savings, '
        'and empty ones are left out', () {
      final RecurringOverview o = buildRecurringOverview([
        _rule('salary', type: TransactionType.income),
        _rule('rent'),
      ]);
      expect(o.sections.map((s) => s.group), [
        RecurringGroup.bills,
        RecurringGroup.incomeAndSavings,
      ]);
    });

    test('within a section: soonest charge first, and pausing a rule '
        'does not move it', () {
      final RecurringOverview o = buildRecurringOverview([
        _rule('late', next: DateTime(2026, 12, 20)),
        _rule('paused', next: DateTime(2026, 11, 23), active: false),
        _rule('soon', next: DateTime(2026, 11, 25)),
      ]);
      expect(o.sections.single.rules.map((r) => r.id), [
        'paused',
        'soon',
        'late',
      ]);
      expect(o.sections.single.monthlyTotal, 2000);
    });

    test('the yearly figure is exact, not twelve rounded months', () {
      final RecurringOverview o = buildRecurringOverview([
        _rule('y', amount: 10000, frequency: Frequency.yearly),
        _rule('w', amount: 1000, frequency: Frequency.weekly),
        _rule('m', amount: 999),
        _rule('off', amount: 5000, active: false),
      ]);
      expect(o.yearlySpend, 10000 + 52000 + 11988);
    });

    test('income and savings has no subtotal: it mixes money in and out', () {
      final RecurringOverview o = buildRecurringOverview([
        _rule('salary', amount: 300000, type: TransactionType.income),
        _rule('pot', amount: 50000, type: TransactionType.fundDeposit),
      ]);
      expect(o.sections.single.monthlyTotal, isNull);
    });

    test('fund deposits go with income and savings', () {
      final RecurringOverview o = buildRecurringOverview([
        _rule('pot', type: TransactionType.fundDeposit),
      ]);
      expect(o.sections.single.group, RecurringGroup.incomeAndSavings);
      expect(o.monthlySpend, 0);
    });

    test('nothing at all', () {
      final RecurringOverview o = buildRecurringOverview(const []);
      expect(o.sections, isEmpty);
      expect(o.monthlySpend, 0);
      expect(o.subscriptionCount, 0);
    });
  });

  group('daysUntil', () {
    test('counts calendar days, past dates are today', () {
      final DateTime now = DateTime(2026, 11, 22, 23, 50);
      expect(daysUntil(DateTime(2026, 11, 22), now), 0);
      expect(daysUntil(DateTime(2026, 11, 23), now), 1);
      expect(daysUntil(DateTime(2026, 12, 1), now), 9);
      expect(daysUntil(DateTime(2026, 11, 1), now), 0);
    });
  });

  group('nextUpcomingRule', () {
    test('is the active rule due soonest, ignoring paused ones', () {
      final RecurringRule later = _rule('later', next: DateTime(2026, 12, 9));
      final RecurringRule sooner = _rule('sooner', next: DateTime(2026, 12, 3));
      final RecurringRule paused = _rule(
        'paused',
        next: DateTime(2026, 12, 1),
        active: false,
      );
      expect(nextUpcomingRule([later, paused, sooner]), sooner);
    });

    test('is null with nothing active', () {
      expect(nextUpcomingRule(const []), isNull);
      expect(nextUpcomingRule([_rule('p', active: false)]), isNull);
    });
  });
}
