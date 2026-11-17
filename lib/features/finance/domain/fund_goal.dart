import 'entities/fund.dart';

/// Whether [fund] has a goal: a target above zero.
bool hasGoal(Fund fund) => (fund.targetAmount ?? 0) > 0;

/// Saved so far against [target], uncapped: 1.12 means 112%. Zero when
/// there is no usable [target].
double goalProgress({required int balance, required int? target}) {
  if (target == null || target <= 0) return 0;
  return balance / target;
}

/// [goalProgress] clamped to 0..1, for drawing the ring.
double goalProgressClamped({required int balance, required int? target}) =>
    goalProgress(balance: balance, target: target).clamp(0.0, 1.0);

/// The whole percent shown next to the ring ("112%"); not capped at 100.
int goalPercent({required int balance, required int? target}) =>
    (goalProgress(balance: balance, target: target) * 100).floor();

/// What is still missing, never negative.
int goalRemaining({required int balance, required int? target}) {
  if (target == null || target <= 0) return 0;
  return balance >= target ? 0 : target - balance;
}

/// Whether the balance has met the goal.
bool goalReached({required int balance, required int? target}) =>
    target != null && target > 0 && balance >= target;

/// True when a balance change took a goal from not reached to reached.
/// The one-time celebration fires on this, so it never fires again until
/// the balance drops below the target and crosses it once more.
bool goalCrossed({
  required int previousBalance,
  required int balance,
  required int? target,
}) =>
    goalReached(balance: balance, target: target) &&
    !goalReached(balance: previousBalance, target: target);

/// How to reach a goal by its date.
sealed class GoalPlan {
  const GoalPlan();
}

/// No goal or no date: nothing to plan.
class GoalPlanNone extends GoalPlan {
  const GoalPlanNone();
}

/// Already saved enough.
class GoalPlanReached extends GoalPlan {
  const GoalPlanReached();
}

/// The date is today or earlier and the goal is not reached.
class GoalPlanPassed extends GoalPlan {
  const GoalPlanPassed();
}

/// Save [monthly] minor units a month for [months] months to hit [by].
class GoalPlanMonthly extends GoalPlan {
  const GoalPlanMonthly({
    required this.monthly,
    required this.months,
    required this.by,
  });

  final int monthly;
  final int months;
  final DateTime by;
}

/// Whole calendar months from [today] to [by] (at least 1 while [by] is
/// still ahead): a day-of-month not yet reached does not count as a month.
int monthsUntil(DateTime today, DateTime by) {
  int months = (by.year - today.year) * 12 + by.month - today.month;
  if (by.day < today.day) months -= 1;
  return months < 1 ? 1 : months;
}

/// The monthly amount, in minor units rounded up (so the goal is never
/// missed by a rounding cent), needed to reach [target] by [deadline].
GoalPlan goalPlan({
  required int balance,
  required int? target,
  required DateTime? deadline,
  required DateTime today,
}) {
  if (target == null || target <= 0 || deadline == null) {
    return const GoalPlanNone();
  }
  if (goalReached(balance: balance, target: target)) {
    return const GoalPlanReached();
  }
  final DateTime day = DateTime(today.year, today.month, today.day);
  final DateTime by = DateTime(deadline.year, deadline.month, deadline.day);
  if (!by.isAfter(day)) return const GoalPlanPassed();
  final int months = monthsUntil(day, by);
  final int remaining = target - balance;
  return GoalPlanMonthly(
    monthly: (remaining + months - 1) ~/ months,
    months: months,
    by: by,
  );
}
