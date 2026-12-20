import '../../../core/util/calendar_days.dart';

/// The Monday-to-Sunday week the weekly check-in looks back on, in local
/// wall-clock time. All day arithmetic goes through `calendar_days.dart`, so a
/// DST week (23 or 25 hours long days) still spans exactly seven calendar
/// days.
///
/// The week under review is the most recent one whose Sunday is today or
/// earlier: on a Sunday that is the week ending today, on the following Monday
/// the week that ended yesterday. "Next week" is the seven days after it.
class CheckinWeek {
  const CheckinWeek._(this.start);

  /// Monday 00:00 local.
  final DateTime start;

  /// The week under review at [now].
  factory CheckinWeek.reviewing(DateTime now) {
    final DateTime today = addCalendarDays(now, 0);
    // DateTime.weekday: Monday 1 .. Sunday 7, so Sunday has no days since.
    final int sinceSunday = today.weekday % DateTime.daysPerWeek;
    return CheckinWeek._(addCalendarDays(today, -sinceSunday - 6));
  }

  /// The Monday-to-Sunday week that starts on [monday]'s calendar day.
  factory CheckinWeek.startingOn(DateTime monday) =>
      CheckinWeek._(addCalendarDays(monday, 0));

  /// Local midnight after Sunday: the exclusive end of the week.
  DateTime get end => addCalendarDays(start, 7);

  /// The seven days after the week: `[aheadStart, aheadEnd)`.
  DateTime get aheadStart => end;
  DateTime get aheadEnd => addCalendarDays(start, 14);

  /// Stable key of the week (its Monday as `yyyy-MM-dd`); what "finished for
  /// this week" is stored against.
  String get key {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${start.year.toString().padLeft(4, '0')}-${two(start.month)}-'
        '${two(start.day)}';
  }

  @override
  bool operator ==(Object other) => other is CheckinWeek && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'CheckinWeek($key)';
}

/// Whether [now] falls in the window the Home card is offered: Sunday 00:00
/// to Monday 23:59, local time.
bool isInCheckinWindow(DateTime now) {
  final int weekday = now.toLocal().weekday;
  return weekday == DateTime.sunday || weekday == DateTime.monday;
}

/// Whether Home shows the "Your week together" card at [now]: inside the
/// window, and the week under review is not already finished or swiped away
/// ([doneWeekKey] is the last week stored as done).
bool shouldShowCheckinCard({required DateTime now, String? doneWeekKey}) =>
    isInCheckinWindow(now) && doneWeekKey != CheckinWeek.reviewing(now).key;

/// Sunday 19:00 local time of the first [count] weeks whose Sunday evening is
/// still after [now].
List<DateTime> upcomingCheckinTimes(DateTime now, {int count = 4}) {
  final DateTime local = now.toLocal();
  final DateTime today = addCalendarDays(local, 0);
  final int untilSunday =
      (DateTime.sunday - today.weekday) % DateTime.daysPerWeek;
  DateTime sunday = addCalendarDays(today, untilSunday);
  DateTime at(DateTime day) => DateTime(day.year, day.month, day.day, 19);
  if (!at(sunday).isAfter(local)) sunday = addCalendarDays(sunday, 7);
  return <DateTime>[
    for (int i = 0; i < count; i++) at(addCalendarDays(sunday, 7 * i)),
  ];
}
