import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/testing/fake_device_calendar_source.dart';
import 'package:twogether_app/features/calendar/domain/device_calendar_selection.dart';
import 'package:twogether_app/features/calendar/domain/device_calendar_source.dart';
import 'package:twogether_app/features/calendar/domain/device_events.dart';

DeviceEvent _event(
  String id,
  DateTime start,
  DateTime end, {
  bool allDay = false,
  String calendar = 'work',
}) => DeviceEvent(
  id: id,
  calendarId: calendar,
  calendarName: calendar,
  title: id,
  start: start,
  end: end,
  allDay: allDay,
);

void main() {
  group('defaultDeviceCalendarSelection', () {
    test('picks birthday and holiday calendars when there are any', () {
      final Set<String> chosen = defaultDeviceCalendarSelection(const [
        DeviceCalendarInfo(id: '1', name: 'Work'),
        DeviceCalendarInfo(id: '2', name: 'Birthdays'),
        DeviceCalendarInfo(id: '3', name: 'Praznici u Hrvatskoj'),
        DeviceCalendarInfo(id: '4', name: 'Holidays in Croatia'),
        DeviceCalendarInfo(id: '5', name: 'Family'),
      ]);
      expect(chosen, {'2', '3', '4'});
    });

    test('falls back to every calendar', () {
      final Set<String> chosen = defaultDeviceCalendarSelection(const [
        DeviceCalendarInfo(id: '1', name: 'Work'),
        DeviceCalendarInfo(id: '2', name: 'Family'),
      ]);
      expect(chosen, {'1', '2'});
    });

    test('recognises Google holiday calendars by id', () {
      final Set<String> chosen = defaultDeviceCalendarSelection(const [
        DeviceCalendarInfo(id: '1', name: 'Work'),
        DeviceCalendarInfo(
          id: 'en.croatian#holiday@group.v.calendar.google.com',
          name: 'Croatia',
        ),
      ]);
      expect(chosen, {'en.croatian#holiday@group.v.calendar.google.com'});
    });
  });

  group('deviceEventAsEvent', () {
    test('is marked as a stand-in and keeps the all-day end inclusive', () {
      final stand = deviceEventAsEvent(
        _event(
          'a',
          DateTime(2026, 11, 20),
          DateTime(2026, 11, 22),
          allDay: true,
        ),
      );
      expect(isDeviceEventId(stand.id), isTrue);
      expect(stand.allDay, isTrue);
      expect(stand.endsAt, DateTime(2026, 11, 21));
    });
  });

  group('deviceEventsByDay', () {
    test('lists a multi-day event on every day it covers, all-day first', () {
      final Map<DateTime, List<DeviceEvent>> byDay = deviceEventsByDay(
        [
          _event(
            'timed',
            DateTime(2026, 11, 20, 9),
            DateTime(2026, 11, 20, 10),
          ),
          _event(
            'trip',
            DateTime(2026, 11, 20),
            DateTime(2026, 11, 22),
            allDay: true,
          ),
        ],
        DateTime(2026, 11, 19),
        DateTime(2026, 11, 30),
      );
      expect(byDay.keys.toSet(), {
        DateTime(2026, 11, 20),
        DateTime(2026, 11, 21),
      });
      expect(byDay[DateTime(2026, 11, 20)]!.map((e) => e.id), [
        'trip',
        'timed',
      ]);
    });

    test('a timed event ending at midnight does not cover the next day', () {
      final Map<DateTime, List<DeviceEvent>> byDay = deviceEventsByDay(
        [_event('late', DateTime(2026, 11, 20, 22), DateTime(2026, 11, 21))],
        DateTime(2026, 11, 19),
        DateTime(2026, 11, 30),
      );
      expect(byDay.keys.toSet(), {DateTime(2026, 11, 20)});
    });
  });

  group('DeviceEventsCache', () {
    late FakeDeviceCalendarSource source;
    late DeviceEventsCache cache;

    setUp(() {
      source = FakeDeviceCalendarSource()
        ..currentAccess = DeviceCalendarAccess.granted
        ..phoneEvents = [
          _event('nov', DateTime(2026, 11, 10, 9), DateTime(2026, 11, 10, 10)),
          _event('span', DateTime(2026, 11, 30, 22), DateTime(2026, 12, 1, 2)),
          _event('dec', DateTime(2026, 12, 10, 9), DateTime(2026, 12, 10, 10)),
        ];
      cache = DeviceEventsCache(source);
    });

    test('reads only the months asked for, whole months at a time', () async {
      final List<DeviceEvent> got = await cache.range(
        DateTime(2026, 11, 15),
        DateTime(2026, 11, 22),
        {'work'},
      );
      expect(got, isEmpty);
      expect(source.eventRanges, [(DateTime(2026, 11), DateTime(2026, 12))]);
    });

    test('caches per month and returns a month-spanning event once', () async {
      final List<DeviceEvent> first = await cache.range(
        DateTime(2026, 11, 1),
        DateTime(2027, 1, 1),
        {'work'},
      );
      expect(first.map((e) => e.id), ['nov', 'span', 'dec']);
      expect(source.eventsCalls, 2);

      await cache.range(DateTime(2026, 11, 1), DateTime(2026, 12, 1), {'work'});
      expect(source.eventsCalls, 2, reason: 'served from memory');
    });

    test('clear forces a re-read (app resumed)', () async {
      await cache.range(DateTime(2026, 11, 1), DateTime(2026, 12, 1), {'work'});
      cache.clear();
      await cache.range(DateTime(2026, 11, 1), DateTime(2026, 12, 1), {'work'});
      expect(source.eventsCalls, 2);
    });
  });
}
