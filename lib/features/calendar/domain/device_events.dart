import '../../../core/db/date_only.dart';
import 'device_calendar_source.dart';
import 'entities/event.dart';

/// Prefix of the id of an [Event] that stands for a [DeviceEvent] in the
/// agenda. Such an event only exists in memory, never in Drift.
const String deviceEventIdPrefix = 'device:';

/// The `createdBy` of a stand-in event: neither of us.
const String deviceEventAuthor = 'device';

bool isDeviceEventId(String eventId) => eventId.startsWith(deviceEventIdPrefix);

/// [event] as an agenda [Event] (id `device:<id>`), shaped like the
/// entity's own rules: an all-day end is the last day at midnight.
Event deviceEventAsEvent(DeviceEvent event) {
  DateTime? end;
  if (event.allDay) {
    final DateTime last = deviceEventLastDay(event);
    if (last.isAfter(dateOnly(event.start))) end = last;
  } else if (event.end.isAfter(event.start)) {
    end = event.end;
  }
  return Event(
    id: '$deviceEventIdPrefix${event.id}',
    title: event.title,
    startsAt: event.start,
    endsAt: end,
    allDay: event.allDay,
    location: event.location,
    createdBy: deviceEventAuthor,
    updatedAt: event.start,
  );
}

/// The last calendar day [e] covers (date-only, inclusive): a timed event
/// ending exactly at midnight does not cover that day.
DateTime deviceEventLastDay(DeviceEvent e) {
  final DateTime end = e.end;
  final bool midnight =
      end.hour == 0 &&
      end.minute == 0 &&
      end.second == 0 &&
      end.millisecond == 0;
  if (e.allDay || (end.isAfter(e.start) && midnight)) {
    return DateTime(end.year, end.month, end.day - 1);
  }
  return dateOnly(end);
}

/// Whether [e] covers the calendar day [day].
bool deviceEventCoversDay(DeviceEvent e, DateTime day) {
  final DateTime d = dateOnly(day);
  final DateTime first = dateOnly(e.start);
  final DateTime last = deviceEventLastDay(e).isBefore(first)
      ? first
      : deviceEventLastDay(e);
  return !d.isBefore(first) && !d.isAfter(last);
}

/// [events] grouped by every calendar day in `[firstDay, lastDay]`
/// (date-only, inclusive) they cover; days with none are absent. Each
/// day's list is all-day first, then by start.
Map<DateTime, List<DeviceEvent>> deviceEventsByDay(
  Iterable<DeviceEvent> events,
  DateTime firstDay,
  DateTime lastDay,
) {
  final DateTime first = dateOnly(firstDay);
  final DateTime last = dateOnly(lastDay);
  final Map<DateTime, List<DeviceEvent>> byDay =
      <DateTime, List<DeviceEvent>>{};
  for (final DeviceEvent e in events) {
    final DateTime eFirst = dateOnly(e.start);
    final DateTime eLast = deviceEventLastDay(e).isBefore(eFirst)
        ? eFirst
        : deviceEventLastDay(e);
    DateTime d = eFirst.isBefore(first) ? first : eFirst;
    final DateTime stop = eLast.isAfter(last) ? last : eLast;
    while (!d.isAfter(stop)) {
      byDay.putIfAbsent(d, () => <DeviceEvent>[]).add(e);
      d = DateTime(d.year, d.month, d.day + 1);
    }
  }
  for (final List<DeviceEvent> list in byDay.values) {
    list.sort((DeviceEvent a, DeviceEvent b) {
      if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
      return a.start.compareTo(b.start);
    });
  }
  return byDay;
}

/// Phone events read per month and kept in memory, so swiping the strip
/// back to a month already seen costs nothing. Only the months asked for
/// are ever read. [clear] drops everything (app resumed, selection
/// changed).
class DeviceEventsCache {
  DeviceEventsCache(this._source);

  final DeviceCalendarSource _source;
  final Map<int, Future<List<DeviceEvent>>> _months =
      <int, Future<List<DeviceEvent>>>{};

  static int _key(DateTime d) => d.year * 12 + d.month - 1;

  /// How many months have been read (or are being read).
  int get monthsLoaded => _months.length;

  void clear() => _months.clear();

  /// Events overlapping `[from, to)` from [calendarIds], loading the
  /// months it touches that are not cached yet. An event spanning two
  /// months appears once.
  Future<List<DeviceEvent>> range(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  ) async {
    final DateTime lastDay = to.subtract(const Duration(milliseconds: 1));
    final List<Future<List<DeviceEvent>>> loads = <Future<List<DeviceEvent>>>[];
    for (int k = _key(from); k <= _key(lastDay); k++) {
      loads.add(
        _months.putIfAbsent(k, () {
          final DateTime start = DateTime(k ~/ 12, k % 12 + 1);
          final DateTime end = DateTime(k ~/ 12, k % 12 + 2);
          return _source.events(start, end, calendarIds);
        }),
      );
    }
    final Map<String, DeviceEvent> unique = <String, DeviceEvent>{};
    for (final Future<List<DeviceEvent>> load in loads) {
      for (final DeviceEvent e in await load) {
        if (e.start.isBefore(to) && e.end.isAfter(from) ||
            (e.end == e.start &&
                !e.start.isBefore(from) &&
                e.start.isBefore(to))) {
          unique[e.id] = e;
        }
      }
    }
    return unique.values.toList()
      ..sort((DeviceEvent a, DeviceEvent b) => a.start.compareTo(b.start));
  }
}
