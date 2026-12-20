import '../../../core/db/date_only.dart';
import '../../../core/util/calendar_days.dart';

/// How many days ahead a warranty is considered "expiring soon" for the
/// top strip on the receipt archive.
const int kWarrantyExpiringSoonDays = 60;

/// Presets offered in the expense sheet's warranty picker, plus [custom] for
/// any date chosen in the calendar picker.
enum WarrantyPreset {
  oneYear('1y', 1),
  twoYears('2y', 2),
  threeYears('3y', 3),
  custom('custom', null);

  const WarrantyPreset(this.analyticsValue, this.years);

  /// Stable Pulse event value (`1y` | `2y` | `3y` | `custom`).
  final String analyticsValue;

  /// Whole years added to the expense date, or `null` for [custom].
  final int? years;
}

/// Adds [years] calendar years to [date]'s local calendar day, clamping the
/// day to the target month's last day (e.g. 29 Feb 2024 + 1 year -> 28 Feb
/// 2025) and returning a date-only local midnight value.
DateTime addCalendarYears(DateTime date, int years) {
  final DateTime d = dateOnly(date);
  final int targetYear = d.year + years;
  final int maxDay = DateTime(targetYear, d.month + 1, 0).day;
  final int clampedDay = d.day > maxDay ? maxDay : d.day;
  return DateTime(targetYear, d.month, clampedDay);
}

/// The warranty end date for [preset] counted from [expenseDate], or `null`
/// for [WarrantyPreset.custom].
DateTime? warrantyDateForPreset(DateTime expenseDate, WarrantyPreset preset) {
  final int? years = preset.years;
  if (years == null) return null;
  return addCalendarYears(expenseDate, years);
}

/// Which preset [warrantyUntil] corresponds to relative to [expenseDate], or
/// [WarrantyPreset.custom] if none of the 1/2/3-year presets match.
WarrantyPreset matchingWarrantyPreset(
  DateTime expenseDate,
  DateTime warrantyUntil,
) {
  final DateTime target = dateOnly(warrantyUntil);
  for (final WarrantyPreset preset in const [
    WarrantyPreset.oneYear,
    WarrantyPreset.twoYears,
    WarrantyPreset.threeYears,
  ]) {
    if (isSameCalendarDay(
      warrantyDateForPreset(expenseDate, preset)!,
      target,
    )) {
      return preset;
    }
  }
  return WarrantyPreset.custom;
}

/// Whole calendar days from [today] until [warrantyUntil]: positive while
/// ahead, `0` on the end date itself, negative once expired.
int warrantyDaysLeft(DateTime warrantyUntil, DateTime today) =>
    calendarDaysBetween(today, warrantyUntil);

/// Unit of the friendly "time left" shown for a running warranty.
enum WarrantyLeftUnit { days, months, years }

/// Friendly remaining time: days up to [kWarrantyExpiringSoonDays], then whole
/// months (rounded), and whole years (rounded down) from 24 months on.
({WarrantyLeftUnit unit, int count}) warrantyTimeLeft(int daysLeft) {
  if (daysLeft <= kWarrantyExpiringSoonDays) {
    return (unit: WarrantyLeftUnit.days, count: daysLeft);
  }
  final int months = (daysLeft / 30.4375).round();
  if (months < 24) return (unit: WarrantyLeftUnit.months, count: months);
  return (unit: WarrantyLeftUnit.years, count: daysLeft ~/ 365.25);
}
