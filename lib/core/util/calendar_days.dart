/// DST-safe calendar-day arithmetic in local wall-clock time.
///
/// Every "Today / Tomorrow / Yesterday / in N days" label and countdown in
/// the app routes through these helpers instead of `Duration(days: ...)` or
/// `DateTime.difference(...).inDays`, which count 24-hour blocks and break
/// across time-of-day offsets, UTC timestamps near midnight, and DST changes
/// (23-hour and 25-hour days).
library;

/// Whole calendar days from [from]'s local calendar day to [to]'s local
/// calendar day, DST-safe.
///
/// Positive when [to] is on a later calendar day than [from], `0` on the
/// same day, negative when [to] is earlier.
int calendarDaysBetween(DateTime from, DateTime to) {
  final DateTime a = from.toLocal();
  final DateTime b = to.toLocal();
  return DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

/// Whether [a] and [b] fall on the same local calendar day.
bool isSameCalendarDay(DateTime a, DateTime b) {
  final DateTime la = a.toLocal();
  final DateTime lb = b.toLocal();
  return la.year == lb.year && la.month == lb.month && la.day == lb.day;
}

/// Local midnight [days] calendar days after [date]'s local calendar day,
/// DST-safe (never adds 24-hour blocks).
DateTime addCalendarDays(DateTime date, int days) {
  final DateTime local = date.toLocal();
  return DateTime(local.year, local.month, local.day + days);
}
