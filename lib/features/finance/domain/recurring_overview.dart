import '../../../core/db/converters.dart' show Frequency, TransactionType;
import 'entities/recurring_rule.dart';

/// The groups the Recurring screen shows, in this order.
enum RecurringGroup { subscriptions, bills, incomeAndSavings }

/// One group of rules, soonest charge first. Pausing a rule leaves it in
/// place (it fades instead), so nothing jumps under the finger.
/// [monthlyTotal] counts the active rules only, as a monthly amount; it
/// is `null` for income and savings, which mixes money in and out.
class RecurringSection {
  const RecurringSection({
    required this.group,
    required this.rules,
    required this.monthlyTotal,
  });

  final RecurringGroup group;
  final List<RecurringRule> rules;
  final int? monthlyTotal;
}

/// Everything the Recurring screen's summary and sections need.
/// [monthlySpend] is what goes out every month: active expenses, bills
/// and subscriptions together. Income and fund deposits are not spend.
class RecurringOverview {
  const RecurringOverview({
    required this.monthlySpend,
    required this.yearlySpend,
    required this.subscriptionsMonthly,
    required this.subscriptionCount,
    required this.sections,
  });

  final int monthlySpend;

  /// The same spend over a year, from each rule's own frequency (not
  /// twelve rounded months).
  final int yearlySpend;
  final int subscriptionsMonthly;
  final int subscriptionCount;

  /// Non-empty sections, in [RecurringGroup] order.
  final List<RecurringSection> sections;
}

/// [rule]'s amount as a monthly figure, in minor units: a weekly charge
/// is 52 weeks spread over 12 months, a yearly one a twelfth.
int monthlyEquivalent(RecurringRule rule) => switch (rule.frequency) {
  Frequency.weekly => (rule.amount * 52 / 12).round(),
  Frequency.monthly => rule.amount,
  Frequency.yearly => (rule.amount / 12).round(),
};

/// [rule]'s amount over a year, in minor units.
int yearlyEquivalent(RecurringRule rule) => switch (rule.frequency) {
  Frequency.weekly => rule.amount * 52,
  Frequency.monthly => rule.amount * 12,
  Frequency.yearly => rule.amount,
};

RecurringGroup recurringGroupOf(RecurringRule rule) =>
    rule.type == TransactionType.expense
    ? (rule.isSubscription
          ? RecurringGroup.subscriptions
          : RecurringGroup.bills)
    : RecurringGroup.incomeAndSavings;

RecurringOverview buildRecurringOverview(List<RecurringRule> rules) {
  final Map<RecurringGroup, List<RecurringRule>> byGroup =
      <RecurringGroup, List<RecurringRule>>{};
  for (final RecurringRule rule in rules) {
    byGroup.putIfAbsent(recurringGroupOf(rule), () => []).add(rule);
  }

  int activeMonthly(Iterable<RecurringRule> rs) => rs
      .where((RecurringRule r) => r.isActive)
      .fold(0, (int sum, RecurringRule r) => sum + monthlyEquivalent(r));

  final List<RecurringSection> sections = <RecurringSection>[
    for (final RecurringGroup group in RecurringGroup.values)
      if (byGroup[group] case final List<RecurringRule> members)
        RecurringSection(
          group: group,
          rules: [...members]
            ..sort(
              (RecurringRule a, RecurringRule b) =>
                  a.nextRunOn.compareTo(b.nextRunOn),
            ),
          monthlyTotal: group == RecurringGroup.incomeAndSavings
              ? null
              : activeMonthly(members),
        ),
  ];

  final List<RecurringRule> subscriptions =
      byGroup[RecurringGroup.subscriptions] ?? const <RecurringRule>[];
  final List<RecurringRule> spending = <RecurringRule>[
    ...subscriptions,
    ...?byGroup[RecurringGroup.bills],
  ].where((RecurringRule r) => r.isActive).toList();
  return RecurringOverview(
    yearlySpend: spending.fold(
      0,
      (int sum, RecurringRule r) => sum + yearlyEquivalent(r),
    ),
    monthlySpend:
        activeMonthly(subscriptions) +
        activeMonthly(byGroup[RecurringGroup.bills] ?? const []),
    subscriptionsMonthly: activeMonthly(subscriptions),
    subscriptionCount: subscriptions.where((r) => r.isActive).length,
    sections: sections,
  );
}

/// The active rule that is due soonest, or `null` when none is active.
RecurringRule? nextUpcomingRule(List<RecurringRule> rules) {
  RecurringRule? next;
  for (final RecurringRule rule in rules) {
    if (!rule.isActive) continue;
    if (next == null || rule.nextRunOn.isBefore(next.nextRunOn)) next = rule;
  }
  return next;
}

/// Calendar days from [now] to [next]; a date already passed counts as
/// today (the materializer catches it up on the next launch).
int daysUntil(DateTime next, DateTime now) {
  final int days = DateTime.utc(
    next.year,
    next.month,
    next.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return days < 0 ? 0 : days;
}
