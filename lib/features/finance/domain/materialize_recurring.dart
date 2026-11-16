import '../../../core/db/converters.dart' show Frequency;
import '../../../core/db/date_only.dart' show dateOnly;
import 'entities/recurring_rule.dart';

/// One rule's missed occurrences as of `materializeRecurring`'s `today`,
/// and the `nextRunOn` the rule should advance to afterwards.
typedef MaterializedRun = ({
  RecurringRule rule,
  List<DateTime> occurrences,
  DateTime nextRunOn,
});

/// All dates in and out are date-only values: local midnight.
///
/// Pure: for each active rule in [rules] whose `nextRunOn` is on or
/// before [today] (compared by calendar date; time-of-day is ignored),
/// returns every missed occurrence date up to and including [today] and
/// the rule's new `nextRunOn`. A rule missed for 3 months yields 3
/// occurrences. Inactive rules and rules not yet due are omitted from the
/// result entirely.
///
/// `weekly` advances 7 days at a time; `yearly` advances 1 year at a
/// time, clamped like monthly (29 Feb -> 28 Feb -> ... -> 29 Feb); `monthly` occurrences fall on the rule's original day of month,
/// clamped to the length of each intervening month without drifting off
/// that anchor day (e.g. 31 Jan → 28 Feb → 31 Mar, not 31 Jan → 28 Feb →
/// 28 Mar).
List<MaterializedRun> materializeRecurring(
  List<RecurringRule> rules,
  DateTime today,
) {
  final todayDate = _dateOnly(today);
  final runs = <MaterializedRun>[];

  for (final rule in rules) {
    if (!rule.isActive) continue;

    final anchor = _dateOnly(rule.nextRunOn);
    if (anchor.isAfter(todayDate)) continue;

    final occurrences = <DateTime>[];
    var current = anchor;
    var monthsElapsed = 0;
    while (!current.isAfter(todayDate)) {
      occurrences.add(current);
      monthsElapsed++;
      // Every step is calendar arithmetic from the anchor on local-midnight
      // dates (never `Duration`, which drifts an hour across DST changes).
      current = switch (rule.frequency) {
        Frequency.weekly => DateTime(
          anchor.year,
          anchor.month,
          anchor.day + 7 * monthsElapsed,
        ),
        Frequency.monthly => _addMonthsClamped(anchor, monthsElapsed),
        Frequency.yearly => _addMonthsClamped(anchor, 12 * monthsElapsed),
      };
    }
    runs.add((rule: rule, occurrences: occurrences, nextRunOn: current));
  }

  return runs;
}

DateTime _dateOnly(DateTime value) => dateOnly(value);

/// [anchor] advanced by [months] whole months, clamped to the target
/// month's length so the day-of-month never drifts past a short month.
DateTime _addMonthsClamped(DateTime anchor, int months) {
  final totalMonths = (anchor.month - 1) + months;
  final year = anchor.year + totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final daysInMonth = DateTime(year, month + 1, 0).day;
  final day = anchor.day > daysInMonth ? daysInMonth : anchor.day;
  return DateTime(year, month, day);
}
