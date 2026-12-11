import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/db/date_only.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_fields.dart';

Event _event({
  DateTime? start,
  DateTime? end,
  bool allDay = false,
  String title = 'Dinner',
  String? location,
  RepeatRule rule = RepeatRule.never,
  DateTime? until,
}) => Event(
  id: 'e1',
  title: title,
  startsAt: start ?? DateTime(2026, 3, 15, 19),
  endsAt: end,
  allDay: allDay,
  location: location,
  repeatRule: rule,
  repeatUntil: until,
  createdBy: 'me',
  updatedAt: DateTime.utc(2026),
);

DeviceEvent _copy({
  required DateTime start,
  required DateTime end,
  bool allDay = false,
  String title = 'Dinner',
  String? location,
}) => DeviceEvent(
  id: 'd1',
  calendarId: 'cal',
  calendarName: 'Oboje',
  title: title,
  start: start,
  end: end,
  allDay: allDay,
  location: location,
);

void main() {
  group('timed events', () {
    test('compare as UTC whole seconds, whatever zone they arrive in', () {
      final DateTime local = DateTime(2026, 3, 15, 19, 0, 0, 400);
      final Event a = _event(
        start: local,
        end: local.add(const Duration(hours: 2)),
      );
      final Event b = _event(
        start: local.toUtc().subtract(const Duration(milliseconds: 400)),
        end: local.toUtc().add(const Duration(hours: 2)),
      );
      expect(obojeFingerprint(a), obojeFingerprint(b));
      final PhoneSyncFields f = obojeSyncFields(a);
      expect(f.start, endsWith('Z'));
      expect(f.start, isNot(contains('.4')));
      expect(DateTime.parse(f.start).toLocal().hour, 19);
    });

    test('an event without an end lasts the default hour', () {
      final Event open = _event();
      final Event hour = _event(end: DateTime(2026, 3, 15, 20));
      expect(obojeTimedEnd(open), DateTime(2026, 3, 15, 20));
      expect(obojeSyncFields(open).end, obojeSyncFields(hour).end);
    });

    test('an end not after the start is read as no end', () {
      final Event same = _event(end: DateTime(2026, 3, 15, 19));
      expect(obojeTimedEnd(same), DateTime(2026, 3, 15, 20));
    });

    test('the phone side reads the same instants the same way', () {
      final Event oboje = _event(end: DateTime(2026, 3, 15, 21));
      final DeviceEvent copy = _copy(
        start: DateTime(2026, 3, 15, 19),
        end: DateTime(2026, 3, 15, 21),
      );
      final PhoneSyncFields o = obojeSyncFields(oboje);
      final PhoneSyncFields d = deviceSyncFields(copy);
      expect(
        (d.start, d.end, d.title, d.allDay),
        (o.start, o.end, o.title, o.allDay),
      );
    });

    test('a phone end before its start is read as the start', () {
      final DeviceEvent copy = _copy(
        start: DateTime(2026, 3, 15, 19),
        end: DateTime(2026, 3, 15, 18),
      );
      final PhoneSyncFields d = deviceSyncFields(copy);
      expect(d.end, d.start);
    });
  });

  group('all-day events', () {
    test('a one-day event ends (exclusive) the next day', () {
      final Event e = _event(start: DateTime(2026, 3, 15), allDay: true);
      final PhoneSyncFields f = obojeSyncFields(e);
      expect(f.start, '2026-03-15');
      expect(f.end, '2026-03-16');
      expect(obojeAllDayEndExclusive(e), DateTime(2026, 3, 16));
    });

    test('a multi-day event turns its inclusive last day exclusive', () {
      final Event e = _event(
        start: DateTime(2026, 3, 15),
        end: DateTime(2026, 3, 17),
        allDay: true,
      );
      expect(obojeSyncFields(e).end, '2026-03-18');
    });

    test('decoded from 12:00 UTC storage, the day never shifts', () {
      final DateTime stored = calendarDateToStorage(DateTime(2026, 3, 15));
      final Event e = _event(
        start: calendarDateFromStorage(stored),
        allDay: true,
      );
      expect(obojeSyncFields(e).start, '2026-03-15');
    });

    test('a month end rolls into the next month', () {
      final Event e = _event(start: DateTime(2026, 2, 28), allDay: true);
      expect(obojeSyncFields(e).end, '2026-03-01');
    });

    test('the phone side matches Oboje for the same days', () {
      final Event e = _event(
        start: DateTime(2026, 3, 15),
        end: DateTime(2026, 3, 16),
        allDay: true,
      );
      final DeviceEvent copy = _copy(
        start: DateTime(2026, 3, 15),
        end: DateTime(2026, 3, 17),
        allDay: true,
      );
      final PhoneSyncFields o = obojeSyncFields(e);
      final PhoneSyncFields d = deviceSyncFields(copy);
      expect((d.start, d.end), (o.start, o.end));
    });

    test('a phone all-day event with no length covers its one day', () {
      final DeviceEvent copy = _copy(
        start: DateTime(2026, 3, 15),
        end: DateTime(2026, 3, 15),
        allDay: true,
      );
      expect(deviceSyncFields(copy).end, '2026-03-16');
    });
  });

  group('text fields', () {
    test('titles are trimmed and an empty place is no place', () {
      final Event a = _event(title: ' Dinner ', location: '  ');
      final Event b = _event(title: 'Dinner');
      expect(obojeFingerprint(a), obojeFingerprint(b));
      expect(obojeSyncFields(a).location, isNull);
    });

    test('a place is trimmed', () {
      expect(obojeSyncFields(_event(location: ' Home ')).location, 'Home');
    });
  });

  group('fingerprints', () {
    test('the Oboje one changes with the repeat rule and its end', () {
      final String base = obojeFingerprint(_event());
      final String weekly = obojeFingerprint(_event(rule: RepeatRule.weekly));
      final String until = obojeFingerprint(
        _event(rule: RepeatRule.weekly, until: DateTime(2026, 6, 1)),
      );
      expect({base, weekly, until}.length, 3);
    });

    test('a leftover until on a one-off event does not count', () {
      expect(
        obojeFingerprint(_event(until: DateTime(2026, 6, 1))),
        obojeFingerprint(_event()),
      );
    });

    test('tells whether it was taken of a repeating event', () {
      expect(obojeFingerprintRepeats(obojeFingerprint(_event())), isFalse);
      expect(
        obojeFingerprintRepeats(
          obojeFingerprint(_event(rule: RepeatRule.everyTwoWeeks)),
        ),
        isTrue,
      );
      expect(obojeFingerprintRepeats(''), isNull);
      expect(obojeFingerprintRepeats('["o1"'), isNull);
    });

    test('the phone one decodes back into its fields', () {
      final DeviceEvent copy = _copy(
        start: DateTime(2026, 3, 15, 19),
        end: DateTime(2026, 3, 15, 20),
        title: 'Dinner, "late"',
        location: 'Home',
      );
      final PhoneSyncFields? back = PhoneSyncFields.decodeDevice(
        deviceFingerprint(copy),
      );
      final PhoneSyncFields read = deviceSyncFields(copy);
      expect(back, isNotNull);
      expect(
        (back!.allDay, back.start, back.end, back.title, back.location),
        (read.allDay, read.start, read.end, read.title, read.location),
      );
    });

    test('an unknown phone fingerprint decodes to nothing', () {
      expect(PhoneSyncFields.decodeDevice(''), isNull);
      expect(PhoneSyncFields.decodeDevice('["d1", 1]'), isNull);
      expect(PhoneSyncFields.decodeDevice('["d1"broken'), isNull);
      expect(PhoneSyncFields.decodeDevice(obojeFingerprint(_event())), isNull);
    });
  });
}
