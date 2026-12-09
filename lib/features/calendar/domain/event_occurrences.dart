import 'dart:math' as math;

import '../../../core/db/converters.dart' show RepeatRule;
import '../../../core/db/date_only.dart';
import '../../../core/util/calendar_days.dart';
import 'entities/event.dart';

/// One concrete occurrence of an [Event] (the event itself when it does not
/// repeat). Occurrences are computed, never stored.
///
/// [start] is a local wall-clock instant. [end] is the end instant of a
/// timed occurrence ([start] when the event has no end), or, for an all-day
/// occurrence, the local midnight AFTER the last covered day (exclusive).
class EventOccurrence {
  const EventOccurrence({
    required this.event,
    required this.start,
    required this.end,
  });

  final Event event;
  final DateTime start;
  final DateTime end;

  bool get allDay => event.allDay;

  /// First calendar day covered (date-only).
  DateTime get firstDay => dateOnly(start);

  /// Last calendar day covered (date-only, inclusive). A timed occurrence
  /// ending exactly at midnight does not cover that day.
  DateTime get lastDay {
    if (allDay) return DateTime(end.year, end.month, end.day - 1);
    if (end.isAfter(start) &&
        end.hour == 0 &&
        end.minute == 0 &&
        end.second == 0 &&
        end.millisecond == 0 &&
        end.microsecond == 0) {
      return DateTime(end.year, end.month, end.day - 1);
    }
    return dateOnly(end);
  }

  bool get isMultiDay => lastDay.isAfter(firstDay);

  /// Whether this occurrence covers the calendar day [day].
  bool coversDay(DateTime day) {
    final DateTime d = dateOnly(day);
    return !d.isBefore(firstDay) && !d.isAfter(lastDay);
  }

  /// The event re-timed to this occurrence, in the entity's own shape (an
  /// all-day end is the last day at midnight, inclusive), so agenda rows can
  /// render it like any event.
  Event toEvent() {
    final DateTime? newEnd = allDay
        ? (lastDay.isAfter(firstDay) ? lastDay : null)
        : (end.isAfter(start) ? end : null);
    return event.copyWith(startsAt: start, endsAt: newEnd);
  }
}

/// Whole calendar days from [a] to [b], DST-safe.
int daysBetween(DateTime a, DateTime b) => calendarDaysBetween(a, b);

int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// The occurrences of [event] that overlap `[from, to)`, soonest first.
///
/// - Repeat rules: daily, weekly, every two weeks, monthly (day clamped to
///   the last day of shorter months, always counted from the original day,
///   so 31 Jan -> 28 Feb -> 31 Mar), yearly (29 Feb -> 28 Feb in common
///   years). [Event.repeatUntil] is inclusive and compared by calendar day.
/// - Each occurrence keeps the series' local wall-clock time (built from
///   year/month/day/hour/minute, never by adding 24h), so it survives DST
///   changes. A timed end keeps its own wall-clock time and day offset.
/// - A multi-day event (all-day with an inclusive end date, or timed past
///   midnight) is returned once and overlaps every day it covers.
/// - Efficient for far-future ranges: the first candidate index is computed
///   arithmetically, then candidates are walked only until `to`. At most
///   [maxOccurrences] are returned.
List<EventOccurrence> occurrencesInRange(
  Event event,
  DateTime from,
  DateTime to, {
  int maxOccurrences = 2000,
}) {
  final DateTime localFrom = from.toLocal();
  final DateTime localTo = to.toLocal();
  final DateTime s0 = event.startsAt.toLocal();
  final DateTime? rawEnd = event.endsAt?.toLocal();
  final bool allDay = event.allDay;
  final DateTime startDay = dateOnly(s0);

  // Day offset of the end relative to the start, and the timed end clock.
  int endOffset = 0;
  DateTime? timedEnd;
  if (allDay) {
    if (rawEnd != null && !dateOnly(rawEnd).isBefore(startDay)) {
      endOffset = daysBetween(startDay, rawEnd);
    }
  } else if (rawEnd != null && rawEnd.isAfter(s0)) {
    timedEnd = rawEnd;
    endOffset = daysBetween(startDay, rawEnd);
  }

  final DateTime? until = event.repeatUntil == null
      ? null
      : dateOnly(event.repeatUntil!);
  final RepeatRule rule = event.repeatRule;

  DateTime startOf(int n) {
    final int h = s0.hour, mi = s0.minute;
    switch (rule) {
      case RepeatRule.never:
        return s0;
      case RepeatRule.daily:
        return DateTime(s0.year, s0.month, s0.day + n, h, mi);
      case RepeatRule.weekly:
        return DateTime(s0.year, s0.month, s0.day + 7 * n, h, mi);
      case RepeatRule.everyTwoWeeks:
        return DateTime(s0.year, s0.month, s0.day + 14 * n, h, mi);
      case RepeatRule.monthly:
        final int total = s0.year * 12 + (s0.month - 1) + n;
        final int y = total ~/ 12;
        final int m = total % 12 + 1;
        return DateTime(y, m, math.min(s0.day, _daysInMonth(y, m)), h, mi);
      case RepeatRule.yearly:
        final int y = s0.year + n;
        return DateTime(
          y,
          s0.month,
          math.min(s0.day, _daysInMonth(y, s0.month)),
          h,
          mi,
        );
    }
  }

  // First candidate index that could still reach `from`: occurrences that
  // start before (from - span) cannot overlap it.
  final DateTime lowDay = DateTime(
    localFrom.year,
    localFrom.month,
    localFrom.day - endOffset - 1,
  );
  final int low = math.max(0, daysBetween(startDay, lowDay));
  final int first = switch (rule) {
    RepeatRule.never => 0,
    RepeatRule.daily => low,
    RepeatRule.weekly => low ~/ 7,
    RepeatRule.everyTwoWeeks => low ~/ 14,
    RepeatRule.monthly => math.max(
      0,
      (lowDay.year * 12 + lowDay.month) - (s0.year * 12 + s0.month),
    ),
    RepeatRule.yearly => math.max(0, lowDay.year - s0.year),
  };

  final List<EventOccurrence> result = <EventOccurrence>[];
  for (int n = first; result.length < maxOccurrences; n++) {
    final DateTime start = startOf(n);
    if (!start.isBefore(localTo)) break;
    if (until != null && dateOnly(start).isAfter(until)) break;

    final DateTime day = dateOnly(start);
    final DateTime end = allDay
        ? DateTime(day.year, day.month, day.day + endOffset + 1)
        : timedEnd == null
        ? start
        : DateTime(
            day.year,
            day.month,
            day.day + endOffset,
            timedEnd.hour,
            timedEnd.minute,
          );
    final bool overlaps =
        end.isAfter(localFrom) || (end == start && !start.isBefore(localFrom));
    if (overlaps) {
      result.add(EventOccurrence(event: event, start: start, end: end));
    }
    if (rule == RepeatRule.never) break;
  }
  return result;
}

/// The first occurrence of [event] that starts at or after [now] (for timed
/// events) or has not yet ended (for all-day events, so an all-day event
/// happening today remains current all day), or `null` when there is none.
EventOccurrence? nextOccurrence(Event event, DateTime now) {
  final DateTime localNow = now.toLocal();
  final DateTime s0 = event.startsAt.toLocal();
  if (event.repeatRule == RepeatRule.never) {
    final EventOccurrence? occ = occurrencesInRange(
      event,
      localNow,
      DateTime(s0.year, s0.month, s0.day + 1),
    ).firstOrNull;
    if (occ == null) return null;
    if (event.allDay) return occ.end.isAfter(localNow) ? occ : null;
    return occ.start.isBefore(localNow) ? null : occ;
  }
  final DateTime to = DateTime(localNow.year + 2, localNow.month, localNow.day);
  for (final EventOccurrence o in occurrencesInRange(
    event,
    localNow,
    to,
    maxOccurrences: 20,
  )) {
    if (event.allDay ? o.end.isAfter(localNow) : !o.start.isBefore(localNow)) {
      return o;
    }
  }
  return null;
}

/// Occurrences of [events] grouped by every calendar day in
/// `[firstDay, lastDay]` (date-only, inclusive) that they cover. Days with
/// no occurrence are absent. Each day's list is ordered all-day first, then
/// by start time.
Map<DateTime, List<EventOccurrence>> occurrencesByDay(
  Iterable<Event> events,
  DateTime firstDay,
  DateTime lastDay,
) {
  final DateTime first = dateOnly(firstDay);
  final DateTime last = dateOnly(lastDay);
  final DateTime to = DateTime(last.year, last.month, last.day + 1);
  final Map<DateTime, List<EventOccurrence>> byDay =
      <DateTime, List<EventOccurrence>>{};
  for (final Event event in events) {
    for (final EventOccurrence o in occurrencesInRange(event, first, to)) {
      DateTime d = o.firstDay.isBefore(first) ? first : o.firstDay;
      final DateTime end = o.lastDay.isAfter(last) ? last : o.lastDay;
      while (!d.isAfter(end)) {
        byDay.putIfAbsent(d, () => <EventOccurrence>[]).add(o);
        d = DateTime(d.year, d.month, d.day + 1);
      }
    }
  }
  for (final List<EventOccurrence> list in byDay.values) {
    list.sort((EventOccurrence a, EventOccurrence b) {
      if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
      return a.start.compareTo(b.start);
    });
  }
  return byDay;
}
