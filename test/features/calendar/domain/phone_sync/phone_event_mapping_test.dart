import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_event_mapping.dart';

DeviceEvent _copy({String? url, String? description}) => DeviceEvent(
  id: 'd1',
  calendarId: 'cal',
  calendarName: 'Oboje',
  title: 'Dinner',
  start: DateTime(2026, 3, 15, 19),
  end: DateTime(2026, 3, 15, 20),
  url: url,
  description: description,
);

Event _event({
  DateTime? start,
  DateTime? end,
  bool allDay = false,
  String? location,
  RepeatRule rule = RepeatRule.never,
  DateTime? until,
}) => Event(
  id: 'ev-1',
  title: ' Dinner ',
  startsAt: start ?? DateTime(2026, 3, 15, 19),
  endsAt: end,
  allDay: allDay,
  location: location,
  repeatRule: rule,
  repeatUntil: until,
  createdBy: 'me',
  updatedAt: DateTime.utc(2026),
);

void main() {
  group('marker', () {
    test('the url and the notes line point at the event', () {
      expect(obojeEventUrl('ev-1'), 'oboje://calendar?event=ev-1');
      expect(obojeMarkerLine('ev-1'), 'Oboje · oboje://calendar?event=ev-1');
    });

    test('an export is recognised by its url', () {
      expect(obojeEventIdOf(_copy(url: obojeEventUrl('ev-1'))), 'ev-1');
    });

    test('an export whose url was dropped is recognised by its notes', () {
      final DeviceEvent copy = _copy(
        description: 'Bring wine\n${obojeMarkerLine('ev-2')}',
      );
      expect(obojeEventIdOf(copy), 'ev-2');
      expect(hasObojeMarker(copy, 'ev-2'), isTrue);
      expect(hasObojeMarker(copy, 'ev-1'), isFalse);
    });

    test('other events are not exports', () {
      expect(obojeEventIdOf(_copy()), isNull);
      expect(obojeEventIdOf(_copy(url: 'https://meet.example.com')), isNull);
      expect(obojeEventIdOf(_copy(description: 'Just notes')), isNull);
    });

    test('notes keep what the user wrote and end with one marker', () {
      expect(notesWithMarker(null, 'ev-1'), obojeMarkerLine('ev-1'));
      expect(
        notesWithMarker('Bring wine\n\n', 'ev-1'),
        'Bring wine\n${obojeMarkerLine('ev-1')}',
      );
      expect(
        notesWithMarker(
          'Bring wine\n${obojeMarkerLine('old')}\nParking at the back',
          'ev-1',
        ),
        'Bring wine\nParking at the back\n${obojeMarkerLine('ev-1')}',
      );
    });
  });

  group('repeat rules', () {
    test('map Oboje rules to the phone, every two weeks as interval 2', () {
      DeviceRepeat? map(RepeatRule r) => deviceRepeatFor(r, allDay: false);
      expect(map(RepeatRule.never), isNull);
      expect(
        map(RepeatRule.daily),
        const DeviceRepeat(DeviceRepeatFrequency.daily),
      );
      expect(
        map(RepeatRule.weekly),
        const DeviceRepeat(DeviceRepeatFrequency.weekly),
      );
      expect(
        map(RepeatRule.everyTwoWeeks),
        const DeviceRepeat(DeviceRepeatFrequency.weekly, interval: 2),
      );
      expect(
        map(RepeatRule.monthly),
        const DeviceRepeat(DeviceRepeatFrequency.monthly),
      );
      expect(
        map(RepeatRule.yearly),
        const DeviceRepeat(DeviceRepeatFrequency.yearly),
      );
    });

    test('a timed series ends at the last second of its until day', () {
      final DeviceRepeat? r = deviceRepeatFor(
        RepeatRule.weekly,
        until: DateTime(2026, 6, 30),
        allDay: false,
      );
      expect(r!.until!.isUtc, isTrue);
      expect(r.until, DateTime(2026, 6, 30, 23, 59, 59).toUtc());
    });

    test('an all-day series ends at UTC midnight of its until day', () {
      final DeviceRepeat? r = deviceRepeatFor(
        RepeatRule.daily,
        until: DateTime(2026, 6, 30),
        allDay: true,
      );
      expect(r!.until, DateTime.utc(2026, 6, 30));
    });

    test('map back to Oboje, the until day unchanged', () {
      for (final RepeatRule rule in RepeatRule.values) {
        for (final bool allDay in <bool>[false, true]) {
          final DeviceRepeat? there = deviceRepeatFor(
            rule,
            until: DateTime(2026, 6, 30),
            allDay: allDay,
          );
          final back = obojeRepeatFor(there, allDay: allDay)!;
          expect(back.rule, rule);
          expect(
            back.until,
            rule == RepeatRule.never ? isNull : DateTime(2026, 6, 30),
          );
        }
      }
    });

    test('phone rules Oboje has no word for map to nothing', () {
      expect(
        obojeRepeatFor(
          const DeviceRepeat(DeviceRepeatFrequency.daily, interval: 3),
          allDay: false,
        ),
        isNull,
      );
      expect(
        obojeRepeatFor(
          const DeviceRepeat(DeviceRepeatFrequency.monthly, interval: 2),
          allDay: false,
        ),
        isNull,
      );
    });
  });

  group('draft', () {
    test('a timed event without an end gets an hour, a url and the marker', () {
      final DeviceEventDraft d = deviceDraftFor(_event(location: ' '));
      expect(d.title, 'Dinner');
      expect(d.start, DateTime(2026, 3, 15, 19));
      expect(d.end, DateTime(2026, 3, 15, 20));
      expect(d.allDay, isFalse);
      expect(d.location, isNull);
      expect(d.url, 'oboje://calendar?event=ev-1');
      expect(d.description, obojeMarkerLine('ev-1'));
      expect(d.repeat, isNull);
    });

    test('an all-day event passes local days with an exclusive end', () {
      final DeviceEventDraft d = deviceDraftFor(
        _event(
          start: DateTime(2026, 3, 15),
          end: DateTime(2026, 3, 16),
          allDay: true,
        ),
      );
      expect(d.start, DateTime(2026, 3, 15));
      expect(d.end, DateTime(2026, 3, 17));
      expect(d.allDay, isTrue);
    });

    test('a series carries its rule and until', () {
      final DeviceEventDraft d = deviceDraftFor(
        _event(rule: RepeatRule.everyTwoWeeks, until: DateTime(2026, 6, 30)),
      );
      expect(
        d.repeat,
        DeviceRepeat(
          DeviceRepeatFrequency.weekly,
          interval: 2,
          until: DateTime(2026, 6, 30, 23, 59, 59).toUtc(),
        ),
      );
    });

    test('existing notes are kept', () {
      final DeviceEventDraft d = deviceDraftFor(_event(), notes: 'Mine');
      expect(d.description, 'Mine\n${obojeMarkerLine('ev-1')}');
    });
  });

  group('accounts', () {
    DeviceCalendarAccount account(String? type, String? name) =>
        DeviceCalendarInfo(
          id: 'c',
          name: 'C',
          accountType: type,
          accountName: name,
        ).account;

    test('are read from the platform type and the account name', () {
      expect(account('caldav', 'iCloud'), DeviceCalendarAccount.icloud);
      expect(account('caldav', 'me@gmail.com'), DeviceCalendarAccount.google);
      expect(
        account('com.google', 'me@work.com'),
        DeviceCalendarAccount.google,
      );
      expect(account('local', 'On My iPhone'), DeviceCalendarAccount.local);
      expect(account('LOCAL', 'local'), DeviceCalendarAccount.local);
      expect(account('exchange', 'Work'), DeviceCalendarAccount.exchange);
      expect(
        account('com.android.exchange', 'Work'),
        DeviceCalendarAccount.exchange,
      );
      expect(account('caldav', 'Fastmail'), DeviceCalendarAccount.other);
      expect(account(null, null), DeviceCalendarAccount.other);
    });
  });
}
