import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/fund_goal.dart';

void main() {
  group('progress', () {
    test('is balance over target', () {
      expect(
        goalProgress(balance: 124000, target: 300000),
        closeTo(0.4133, 1e-3),
      );
      expect(goalPercent(balance: 124000, target: 300000), 41);
    });

    test('over target is allowed uncapped, the ring clamps', () {
      expect(
        goalProgress(balance: 336000, target: 300000),
        closeTo(1.12, 1e-9),
      );
      expect(goalPercent(balance: 336000, target: 300000), 112);
      expect(goalProgressClamped(balance: 336000, target: 300000), 1);
    });

    test('negative balance clamps to zero, no target is zero', () {
      expect(goalProgressClamped(balance: -5, target: 100), 0);
      expect(goalProgress(balance: 100, target: null), 0);
      expect(goalProgress(balance: 100, target: 0), 0);
    });
  });

  test('remaining never goes negative', () {
    expect(goalRemaining(balance: 100, target: 300), 200);
    expect(goalRemaining(balance: 400, target: 300), 0);
    expect(goalRemaining(balance: 400, target: null), 0);
  });

  test('hasGoal needs a positive target', () {
    const Fund f = Fund(id: 'a', name: 'n', icon: 'x');
    expect(hasGoal(f), isFalse);
    expect(hasGoal(f.copyWith(targetAmount: 0)), isFalse);
    expect(hasGoal(f.copyWith(targetAmount: 1)), isTrue);
  });

  test('goalCrossed only on the way up past the target', () {
    expect(goalCrossed(previousBalance: 90, balance: 100, target: 100), isTrue);
    expect(
      goalCrossed(previousBalance: 100, balance: 120, target: 100),
      isFalse,
    );
    expect(goalCrossed(previousBalance: 50, balance: 60, target: 100), isFalse);
    expect(
      goalCrossed(previousBalance: 120, balance: 90, target: 100),
      isFalse,
    );
    expect(goalCrossed(previousBalance: 0, balance: 90, target: null), isFalse);
  });

  group('plan', () {
    final DateTime today = DateTime(2026, 11, 17, 15, 30);

    GoalPlan plan(int balance, int? target, DateTime? deadline) => goalPlan(
      balance: balance,
      target: target,
      deadline: deadline,
      today: today,
    );

    test('none without a date or a target', () {
      expect(plan(0, 100, null), isA<GoalPlanNone>());
      expect(plan(0, null, DateTime(2027)), isA<GoalPlanNone>());
    });

    test('reached wins over a passed date', () {
      expect(plan(100, 100, DateTime(2026, 1, 1)), isA<GoalPlanReached>());
    });

    test('passed for today or earlier', () {
      expect(plan(0, 100, DateTime(2026, 11, 17)), isA<GoalPlanPassed>());
      expect(plan(0, 100, DateTime(2026, 10, 1)), isA<GoalPlanPassed>());
    });

    test('splits the remainder over whole months, rounded up', () {
      final GoalPlanMonthly p =
          plan(130000, 300000, DateTime(2027, 6, 17)) as GoalPlanMonthly;
      expect(p.months, 7);
      // 170000 / 7 = 24285.71 -> 24286.
      expect(p.monthly, 24286);
    });

    test('an exact division is not rounded up', () {
      final GoalPlanMonthly p =
          plan(0, 7000, DateTime(2027, 6, 17)) as GoalPlanMonthly;
      expect(p.monthly, 1000);
    });

    test('an unreached day of month does not count as a month', () {
      expect(monthsUntil(DateTime(2026, 11, 17), DateTime(2027, 6, 10)), 6);
      expect(monthsUntil(DateTime(2026, 11, 17), DateTime(2027, 6, 17)), 7);
    });

    test('less than a month ahead needs the full remainder', () {
      final GoalPlanMonthly p =
          plan(0, 5000, DateTime(2026, 11, 30)) as GoalPlanMonthly;
      expect(p.months, 1);
      expect(p.monthly, 5000);
    });
  });
}
