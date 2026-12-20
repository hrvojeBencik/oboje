import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_event_mapping.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_fields.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_models.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_planner.dart';

final DateTime _now = DateTime(2026, 3, 15, 12);

Event _event(
  String id, {
  DateTime? start,
  DateTime? end,
  bool allDay = false,
  String title = 'Dinner',
  String? location,
  RepeatRule rule = RepeatRule.never,
  bool personal = false,
  String createdBy = 'me',
}) => Event(
  id: id,
  title: title,
  startsAt: start ?? DateTime(2026, 3, 20, 19),
  endsAt: end,
  allDay: allDay,
  location: location,
  repeatRule: rule,
  isPersonal: personal,
  createdBy: createdBy,
  updatedAt: _now,
);

/// The phone's copy of [e] as Oboje wrote it.
DeviceEvent _copyOf(
  Event e, {
  String? deviceId,
  String calendar = 'cal',
  String? title,
  DateTime? start,
  DateTime? end,
  bool? allDay,
  String? location,
  bool marker = true,
  String? notes,
  bool canceled = false,
}) {
  final DeviceEventDraft d = deviceDraftFor(e);
  return DeviceEvent(
    id: deviceId ?? 'd-${e.id}',
    eventId: deviceId ?? 'd-${e.id}',
    calendarId: calendar,
    calendarName: 'Oboje',
    title: title ?? d.title,
    start: start ?? d.start,
    end: end ?? d.end,
    allDay: allDay ?? d.allDay,
    location: location ?? d.location,
    description: marker ? d.description : notes,
    url: marker ? d.url : null,
    isRecurring: d.repeat != null,
    canceled: canceled,
  );
}

PhoneLink _link(Event e, {String partnership = 'p1', String? obojeFp}) =>
    PhoneLink(
      eventId: e.id,
      partnershipId: partnership,
      calendarId: 'cal',
      deviceEventId: 'd-${e.id}',
      obojeFp: obojeFp ?? obojeFingerprint(e),
      deviceFp: deviceFingerprint(_copyOf(e)),
      syncedAt: _now,
    );

PhoneSyncPlan _plan({
  List<Event> events = const <Event>[],
  List<PhoneLink> links = const <PhoneLink>[],
  Map<String, DeviceEvent?> reads = const <String, DeviceEvent?>{},
  Map<String, DeviceEvent> markers = const <String, DeviceEvent>{},
  Set<String> elsewhere = const <String>{},
  bool calendarExists = true,
  bool restore = false,
}) => planPhoneSync(
  PhoneSyncInput(
    now: _now,
    me: 'me',
    partnershipId: 'p1',
    calendarId: 'cal',
    calendarExists: calendarExists,
    events: events,
    links: links,
    reads: reads,
    markerCopies: markers,
    foundElsewhere: elsewhere,
    restoreMissing: restore,
  ),
);

/// [n] linked events, all read back unchanged except those in [missing].
({List<Event> events, List<PhoneLink> links, Map<String, DeviceEvent?> reads})
_linked(int n, {Set<int> missing = const <int>{}}) {
  final List<Event> events = <Event>[for (int i = 0; i < n; i++) _event('e$i')];
  return (
    events: events,
    links: <PhoneLink>[for (final Event e in events) _link(e)],
    reads: <String, DeviceEvent?>{
      for (int i = 0; i < n; i++)
        events[i].id: missing.contains(i) ? null : _copyOf(events[i]),
    },
  );
}

void main() {
  group('push', () {
    test('a new event is added to the phone', () {
      final Event e = _event('e1');
      final PhoneSyncPlan plan = _plan(events: [e]);
      expect(plan.actions, [isA<CreatePhoneCopy>()]);
      expect((plan.actions.single as CreatePhoneCopy).event.id, 'e1');
    });

    test("the partner's \"just me\" events and long-past ones are not", () {
      final PhoneSyncPlan plan = _plan(
        events: [
          _event('theirs', personal: true, createdBy: 'partner'),
          _event('old', start: DateTime(2026, 1, 1, 9)),
        ],
      );
      expect(plan.isEmpty, isTrue);
    });

    test('my own "just me" events are', () {
      final PhoneSyncPlan plan = _plan(
        events: [_event('mine', personal: true)],
      );
      expect(plan.actions, [isA<CreatePhoneCopy>()]);
    });

    test('nothing changed on either side: nothing to do', () {
      final Event e = _event('e1');
      expect(_plan(events: [e], links: [_link(e)]).isEmpty, isTrue);
      expect(
        _plan(
          events: [e],
          links: [_link(e)],
          reads: {e.id: _copyOf(e)},
        ).isEmpty,
        isTrue,
      );
    });

    test('an Oboje edit updates the copy in place', () {
      final Event before = _event('e1');
      final Event after = before.copyWith(title: 'Late dinner');
      final PhoneSyncPlan plan = _plan(events: [after], links: [_link(before)]);
      final UpdatePhoneCopy update = plan.actions.single as UpdatePhoneCopy;
      expect(update.event.title, 'Late dinner');
      expect(update.mode, PhoneUpdateMode.oneOff);
      expect(update.writeNotes, isFalse);
    });

    test('a series is updated as a whole', () {
      final Event before = _event('e1', rule: RepeatRule.weekly);
      final Event after = before.copyWith(title: 'Yoga');
      final UpdatePhoneCopy update =
          _plan(events: [after], links: [_link(before)]).actions.single
              as UpdatePhoneCopy;
      expect(update.mode, PhoneUpdateMode.series);
    });

    test('switching between one-off and repeating recreates the copy', () {
      final Event before = _event('e1');
      final Event after = before.copyWith(repeatRule: RepeatRule.daily);
      final UpdatePhoneCopy update =
          _plan(events: [after], links: [_link(before)]).actions.single
              as UpdatePhoneCopy;
      expect(update.mode, PhoneUpdateMode.recreate);
    });

    test('a link with an unknown kind recreates the copy', () {
      final Event e = _event('e1');
      final UpdatePhoneCopy update =
          _plan(
                events: [e],
                links: [_link(e, obojeFp: '')],
              ).actions.single
              as UpdatePhoneCopy;
      expect(update.mode, PhoneUpdateMode.recreate);
    });

    test('an Oboje deletion removes the copy', () {
      final Event e = _event('e1');
      final PhoneSyncPlan plan = _plan(links: [_link(e)]);
      expect((plan.actions.single as DeletePhoneCopy).link.eventId, 'e1');
    });

    test('an event that became the partner\'s "just me" is removed', () {
      final Event before = _event('e1', createdBy: 'partner');
      final Event after = before.copyWith(isPersonal: true);
      final PhoneSyncPlan plan = _plan(events: [after], links: [_link(before)]);
      expect(plan.actions.single, isA<DeletePhoneCopy>());
    });

    test('copies of another space are removed', () {
      final Event e = _event('e1');
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e, partnership: 'old')],
      );
      expect(plan.actions.first, isA<DeletePhoneCopy>());
      expect(plan.actions.last, isA<CreatePhoneCopy>());
    });

    test('a copy of an event that aged out is left alone', () {
      final Event old = _event('old', start: DateTime(2026, 1, 1, 9));
      final Event changed = old.copyWith(title: 'Changed');
      expect(_plan(events: [changed], links: [_link(old)]).isEmpty, isTrue);
      expect(
        _plan(
          events: [old],
          links: [_link(old)],
          reads: {old.id: null},
        ).isEmpty,
        isTrue,
      );
    });
  });

  group('pull', () {
    test('a phone edit is brought into Oboje with both new fingerprints', () {
      final Event e = _event('e1', location: 'Home');
      final DeviceEvent copy = _copyOf(e, title: 'Dinner at Ana', location: '');
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: copy},
      );
      final ApplyPhoneEdit apply = plan.actions.single as ApplyPhoneEdit;
      expect(apply.patch.title, 'Dinner at Ana');
      expect(apply.patch.locationChanged, isTrue);
      expect(apply.patch.location, isNull);
      expect(apply.patch.timesChanged, isFalse);
      expect(apply.link.deviceFp, deviceFingerprint(copy));
      expect(
        apply.link.obojeFp,
        obojeFingerprint(e.copyWith(title: 'Dinner at Ana', location: null)),
      );
    });

    test('when both sides changed, Oboje wins', () {
      final Event before = _event('e1');
      final Event after = before.copyWith(title: 'Oboje title');
      final PhoneSyncPlan plan = _plan(
        events: [after],
        links: [_link(before)],
        reads: {after.id: _copyOf(before, title: 'Phone title')},
      );
      final UpdatePhoneCopy update = plan.actions.single as UpdatePhoneCopy;
      expect(update.event.title, 'Oboje title');
    });

    test('phone edits to a series stay in the phone', () {
      final Event e = _event('e1', rule: RepeatRule.weekly);
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: _copyOf(e, title: 'Changed in phone')},
      );
      expect(plan.isEmpty, isTrue);
    });

    test('a one-off made repeating in the phone is not pulled', () {
      final Event e = _event('e1');
      final DeviceEvent copy = _copyOf(e, title: 'Every week now');
      final DeviceEvent series = DeviceEvent(
        id: copy.id,
        calendarId: copy.calendarId,
        calendarName: copy.calendarName,
        title: copy.title,
        start: copy.start,
        end: copy.end,
        description: copy.description,
        isRecurring: true,
      );
      expect(
        _plan(events: [e], links: [_link(e)], reads: {e.id: series}).isEmpty,
        isTrue,
      );
    });

    test('a link without a known phone fingerprint lets Oboje win', () {
      final Event e = _event('e1');
      final PhoneLink link = PhoneLink(
        eventId: e.id,
        partnershipId: 'p1',
        calendarId: 'cal',
        deviceEventId: 'd-e1',
        obojeFp: obojeFingerprint(e),
        deviceFp: '',
        syncedAt: _now,
      );
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [link],
        reads: {e.id: _copyOf(e, title: 'Other')},
      );
      expect(plan.actions.single, isA<UpdatePhoneCopy>());
    });

    test('a lost marker is written again, keeping the notes', () {
      final Event e = _event('e1');
      final DeviceEvent copy = _copyOf(e, marker: false);
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: copy},
      );
      final UpdatePhoneCopy update = plan.actions.single as UpdatePhoneCopy;
      expect(update.writeNotes, isTrue);
      expect(update.mode, PhoneUpdateMode.oneOff);
    });

    test('an emptied title in the phone is not pulled: Oboje\'s goes back', () {
      final Event e = _event('e1');
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: _copyOf(e, title: '  ')},
      );
      final UpdatePhoneCopy update = plan.actions.single as UpdatePhoneCopy;
      expect(update.event.title, 'Dinner');
      expect(update.mode, PhoneUpdateMode.oneOff);
      expect(update.writeNotes, isFalse);
    });

    test('a phone edit that also lost the marker writes the marker back', () {
      final Event e = _event('e1');
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {
          e.id: _copyOf(e, title: 'Lunch', marker: false, notes: 'Bring wine'),
        },
      );
      final ApplyPhoneEdit apply = plan.actions.single as ApplyPhoneEdit;
      expect(apply.patch.title, 'Lunch');
      expect(apply.writeNotes, isTrue);
      expect(apply.notes, 'Bring wine');
    });

    test('a series edited in the phone that lost its marker gets Oboje\'s '
        'series back with the marker, keeping the notes', () {
      final Event e = _event('e1', rule: RepeatRule.weekly);
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {
          e.id: _copyOf(e, title: 'Gym!', marker: false, notes: 'Bring towel'),
        },
      );
      final UpdatePhoneCopy update = plan.actions.single as UpdatePhoneCopy;
      expect(update.mode, PhoneUpdateMode.series);
      expect(update.writeNotes, isTrue);
      expect(update.notes, 'Bring towel');
    });

    test('a copy found under a new id is relinked, not deleted', () {
      final Event e = _event('e1');
      final DeviceEvent moved = _copyOf(e, deviceId: 'new-id');
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: null},
        markers: {e.id: moved},
      );
      final SavePhoneLink save = plan.actions.single as SavePhoneLink;
      expect(save.link.deviceEventId, 'new-id');
    });

    test('a copy moved to another calendar is followed there', () {
      final Event e = _event('e1');
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: _copyOf(e, calendar: 'work')},
      );
      final SavePhoneLink save = plan.actions.single as SavePhoneLink;
      expect(save.link.calendarId, 'work');
      expect(save.link.deviceEventId, 'd-e1');
    });

    test('a copy seen only in another calendar is neither adopted nor '
        'deleted', () {
      final Event linked = _event('linked');
      final Event unlinked = _event('unlinked');
      final PhoneSyncPlan plan = _plan(
        events: [linked, unlinked],
        links: [_link(linked)],
        reads: {linked.id: null},
        markers: {unlinked.id: _copyOf(unlinked, calendar: 'shared')},
        elsewhere: {linked.id, unlinked.id},
      );
      expect(plan.actions.whereType<DeleteFromPhone>(), isEmpty);
      expect(plan.actions.whereType<SavePhoneLink>(), isEmpty);
      expect(plan.actions.single, isA<CreatePhoneCopy>());
    });

    test('a stray copy of an unlinked event is adopted, not duplicated', () {
      final Event e = _event('e1');
      final DeviceEvent stray = _copyOf(e, deviceId: 'stray');
      final PhoneSyncPlan plan = _plan(events: [e], markers: {e.id: stray});
      expect(plan.actions, hasLength(2));
      final SavePhoneLink save = plan.actions[0] as SavePhoneLink;
      expect(save.link.deviceEventId, 'stray');
      expect(save.link.obojeFp, '');
      expect(plan.actions[1], isA<UpdatePhoneCopy>());
      expect(plan.actions.whereType<CreatePhoneCopy>(), isEmpty);
    });
  });

  group('deletion in the phone', () {
    test('deletes the Oboje event when every guard holds', () {
      final data = _linked(10, missing: {3});
      final PhoneSyncPlan plan = _plan(
        events: data.events,
        links: data.links,
        reads: data.reads,
      );
      final DeleteFromPhone delete = plan.actions.single as DeleteFromPhone;
      expect(delete.event.id, 'e3');
    });

    test('a cancelled series counts as deleted', () {
      final Event e = _event('e1', rule: RepeatRule.weekly);
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: _copyOf(e, canceled: true)},
      );
      expect(plan.actions.single, isA<DeleteFromPhone>());
    });

    test('a past event that vanished only drops its link', () {
      final Event e = _event('e1', start: DateTime(2026, 3, 10, 9));
      final PhoneSyncPlan plan = _plan(
        events: [e],
        links: [_link(e)],
        reads: {e.id: null},
      );
      expect(plan.actions.single, isA<ForgetPhoneLink>());
    });

    test('an event changed in Oboje is added again instead', () {
      final Event before = _event('e1');
      final Event after = before.copyWith(title: 'New');
      final PhoneSyncPlan plan = _plan(
        events: [after],
        links: [_link(before)],
        reads: {after.id: null},
      );
      expect(plan.actions.single, isA<RecreatePhoneCopy>());
    });

    test('after a pause, missing copies are restored', () {
      final data = _linked(5, missing: {0, 1, 2, 3});
      final PhoneSyncPlan plan = _plan(
        events: data.events,
        links: data.links,
        reads: data.reads,
        restore: true,
      );
      expect(plan.pause, isNull);
      expect(plan.actions.whereType<RecreatePhoneCopy>(), hasLength(4));
      expect(plan.actions.whereType<DeleteFromPhone>(), isEmpty);
    });

    test('a missing calendar pauses and deletes nothing', () {
      final data = _linked(3, missing: {0, 1, 2});
      final PhoneSyncPlan plan = _plan(
        events: data.events,
        links: data.links,
        reads: data.reads,
        calendarExists: false,
      );
      expect(plan.pause, PhoneSyncPauseReason.calendarMissing);
      expect(plan.actions, isEmpty);
    });

    test('too many at once pauses and deletes nothing', () {
      final data = _linked(10, missing: {0, 1, 2});
      final PhoneSyncPlan plan = _plan(
        events: [...data.events, _event('new')],
        links: data.links,
        reads: data.reads,
      );
      expect(plan.pause, PhoneSyncPauseReason.massDelete);
      expect(plan.actions, isEmpty);
    });
  });

  group('mass-delete guard', () {
    test('allows fewer than max(3, 20 %)', () {
      expect(phoneDeletionsAllowed(1, 1), isTrue);
      expect(phoneDeletionsAllowed(2, 2), isTrue);
      expect(phoneDeletionsAllowed(3, 3), isFalse);
      expect(phoneDeletionsAllowed(2, 10), isTrue);
      expect(phoneDeletionsAllowed(3, 10), isFalse);
      expect(phoneDeletionsAllowed(3, 15), isFalse);
      expect(phoneDeletionsAllowed(3, 16), isTrue);
      expect(phoneDeletionsAllowed(19, 100), isTrue);
      expect(phoneDeletionsAllowed(20, 100), isFalse);
    });

    test('2 of 10 vanished is planned, 3 of 10 pauses', () {
      final two = _linked(10, missing: {0, 1});
      expect(
        _plan(
          events: two.events,
          links: two.links,
          reads: two.reads,
        ).actions.whereType<DeleteFromPhone>(),
        hasLength(2),
      );
      final three = _linked(10, missing: {0, 1, 2});
      expect(
        _plan(
          events: three.events,
          links: three.links,
          reads: three.reads,
        ).pause,
        PhoneSyncPauseReason.massDelete,
      );
    });

    test('past events that vanished do not count', () {
      final List<Event> past = <Event>[
        for (int i = 0; i < 5; i++)
          _event('p$i', start: DateTime(2026, 3, 1 + i, 9)),
      ];
      final PhoneSyncPlan plan = _plan(
        events: past,
        links: [for (final Event e in past) _link(e)],
        reads: {for (final Event e in past) e.id: null},
      );
      expect(plan.pause, isNull);
      expect(plan.actions.whereType<ForgetPhoneLink>(), hasLength(5));
    });
  });

  test('actions come in a safe order', () {
    final Event gone = _event('gone');
    final Event edited = _event('edited');
    final Event pushed = _event('pushed');
    final Event fresh = _event('fresh');
    final PhoneSyncPlan plan = _plan(
      events: [
        edited,
        pushed.copyWith(title: 'X'),
        fresh,
      ],
      links: [_link(gone), _link(edited), _link(pushed)],
      reads: {
        edited.id: _copyOf(edited, title: 'From phone'),
        pushed.id: _copyOf(pushed),
      },
    );
    expect(plan.actions.map((a) => a.runtimeType), [
      DeletePhoneCopy,
      ApplyPhoneEdit,
      UpdatePhoneCopy,
      CreatePhoneCopy,
    ]);
  });
}
