import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_event_mapping.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_fields.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_models.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_planner.dart';

Event _event({
  DateTime? start,
  DateTime? end,
  bool allDay = false,
  String? location = 'Home',
}) => Event(
  id: 'e1',
  title: 'Dinner',
  startsAt: start ?? DateTime(2026, 3, 20, 19),
  endsAt: end,
  allDay: allDay,
  location: location,
  createdBy: 'me',
  updatedAt: DateTime.utc(2026),
);

DeviceEvent _copy(
  Event e, {
  String? title,
  DateTime? start,
  DateTime? end,
  bool? allDay,
  String? location,
}) {
  final DeviceEventDraft d = deviceDraftFor(e);
  return DeviceEvent(
    id: 'd1',
    calendarId: 'cal',
    calendarName: 'Oboje',
    title: title ?? d.title,
    start: start ?? d.start,
    end: end ?? d.end,
    allDay: allDay ?? d.allDay,
    location: location ?? d.location,
    description: d.description,
  );
}

/// The patch for a phone edit of [e]'s copy into [edited], and the event
/// after it.
(ObojePatch, Event) _pull(Event e, DeviceEvent edited) {
  final PhoneSyncFields last = deviceSyncFields(_copy(e));
  final ObojePatch patch = obojePatchFromPhone(e, last, edited);
  return (patch, patch.applyTo(e));
}

void main() {
  test('only the title changes when only the title did', () {
    final Event e = _event();
    final (ObojePatch p, Event after) = _pull(e, _copy(e, title: ' Lunch '));
    expect(p.title, 'Lunch');
    expect(p.locationChanged, isFalse);
    expect(p.timesChanged, isFalse);
    expect(after.title, 'Lunch');
    expect(after.location, 'Home');
  });

  test('an emptied title is ignored', () {
    final Event e = _event();
    final (ObojePatch p, _) = _pull(e, _copy(e, title: '  '));
    expect(p.isEmpty, isTrue);
  });

  test('a place can be set and cleared', () {
    final Event e = _event();
    expect(_pull(e, _copy(e, location: 'Ana')).$2.location, 'Ana');
    final (ObojePatch cleared, Event after) = _pull(e, _copy(e, location: ''));
    expect(cleared.locationChanged, isTrue);
    expect(after.location, isNull);
  });

  test('moving an event without an end keeps it without one', () {
    final Event e = _event();
    final (ObojePatch p, Event after) = _pull(
      e,
      _copy(
        e,
        start: DateTime(2026, 3, 21, 18),
        end: DateTime(2026, 3, 21, 19),
      ),
    );
    expect(p.timesChanged, isTrue);
    expect(after.startsAt, DateTime(2026, 3, 21, 18));
    expect(after.endsAt, isNull);
  });

  test('giving an event without an end a length sets its end', () {
    final Event e = _event();
    final (_, Event after) = _pull(e, _copy(e, end: DateTime(2026, 3, 20, 22)));
    expect(after.startsAt, e.startsAt);
    expect(after.endsAt, DateTime(2026, 3, 20, 22));
  });

  test('moving only the start of an event without an end keeps the end the '
      'phone shows', () {
    // 19:00 without an end is 19:00-20:00 in the phone; the start moved to
    // 19:30 there, the end stayed.
    final Event e = _event();
    final (ObojePatch p, Event after) = _pull(
      e,
      _copy(e, start: DateTime(2026, 3, 20, 19, 30)),
    );
    expect(p.timesChanged, isTrue);
    expect(after.startsAt, DateTime(2026, 3, 20, 19, 30));
    expect(after.endsAt, DateTime(2026, 3, 20, 20));
  });

  test('moving only the start keeps the end', () {
    final Event e = _event(end: DateTime(2026, 3, 20, 22));
    final (_, Event after) = _pull(
      e,
      _copy(e, start: DateTime(2026, 3, 20, 18)),
    );
    expect(after.startsAt, DateTime(2026, 3, 20, 18));
    expect(after.endsAt, DateTime(2026, 3, 20, 22));
  });

  test('an all-day end becomes the inclusive last day', () {
    final Event e = _event(start: DateTime(2026, 3, 20), allDay: true);
    final (_, Event longer) = _pull(e, _copy(e, end: DateTime(2026, 3, 23)));
    expect(longer.allDay, isTrue);
    expect(longer.endsAt, DateTime(2026, 3, 22));

    final Event multi = _event(
      start: DateTime(2026, 3, 20),
      end: DateTime(2026, 3, 22),
      allDay: true,
    );
    final (_, Event shorter) = _pull(
      multi,
      _copy(multi, end: DateTime(2026, 3, 21)),
    );
    expect(shorter.endsAt, isNull);
  });

  test('an all-day start moved earlier keeps the days the phone shows', () {
    final Event e = _event(start: DateTime(2026, 3, 20), allDay: true);
    final (_, Event after) = _pull(e, _copy(e, start: DateTime(2026, 3, 18)));
    expect(after.startsAt, DateTime(2026, 3, 18));
    expect(after.endsAt, DateTime(2026, 3, 20));
  });

  test('a timed event made all-day in the phone', () {
    final Event e = _event(end: DateTime(2026, 3, 20, 21));
    final (_, Event after) = _pull(
      e,
      _copy(
        e,
        allDay: true,
        start: DateTime(2026, 3, 20),
        end: DateTime(2026, 3, 21),
      ),
    );
    expect(after.allDay, isTrue);
    expect(after.startsAt, DateTime(2026, 3, 20));
    expect(after.endsAt, isNull);
  });

  test('an all-day event given a time in the phone', () {
    final Event e = _event(start: DateTime(2026, 3, 20), allDay: true);
    final (_, Event after) = _pull(
      e,
      _copy(
        e,
        allDay: false,
        start: DateTime(2026, 3, 20, 10),
        end: DateTime(2026, 3, 20, 11),
      ),
    );
    expect(after.allDay, isFalse);
    expect(after.startsAt, DateTime(2026, 3, 20, 10));
    expect(after.endsAt, DateTime(2026, 3, 20, 11));
  });

  test('a phone event with no length has no end in Oboje', () {
    final Event e = _event(end: DateTime(2026, 3, 20, 21));
    final (_, Event after) = _pull(e, _copy(e, end: DateTime(2026, 3, 20, 19)));
    expect(after.endsAt, isNull);
  });

  test('after a pull both sides read the same', () {
    final Event e = _event(start: DateTime(2026, 3, 20), allDay: true);
    final DeviceEvent edited = _copy(
      e,
      start: DateTime(2026, 3, 22),
      end: DateTime(2026, 3, 25),
      title: 'Trip',
    );
    final (_, Event after) = _pull(e, edited);
    final PhoneSyncFields o = obojeSyncFields(after);
    final PhoneSyncFields d = deviceSyncFields(edited);
    expect(
      (o.allDay, o.start, o.end, o.title),
      (d.allDay, d.start, d.end, d.title),
    );
  });
}
