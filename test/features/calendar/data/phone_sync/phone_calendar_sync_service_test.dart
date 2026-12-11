import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_export_status.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_models.dart';

import 'phone_sync_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PhoneSyncHarness h;

  setUp(() async {
    h = PhoneSyncHarness();
    h.service.start();
    await h.settle();
  });

  tearDown(() => h.dispose());

  /// Turns the export on into a new "Oboje" calendar; returns its id.
  Future<String> enableNew() async {
    expect(
      await h.service.enable(const NewObojeCalendar()),
      PhoneExportOutcome.done,
    );
    await h.settle();
    return (await h.prefs.read()).exportCalendarId!;
  }

  Future<FakePhoneEvent> copyFor(String eventId) async =>
      h.copyOf((await h.linkOf(eventId)).deviceEventId);

  test('while off it asks the phone nothing, even on resume', () async {
    await h.add('Dinner');
    await h.settle();
    h.service.requestPull(force: true);
    await h.service.syncNow();
    await h.settle();

    expect(h.phone.accessCalls, 0);
    expect(h.phone.requestCalls, 0);
    expect(h.phone.writes, isEmpty);
  });

  group('enabling', () {
    test('creates the Oboje calendar and a copy of each event', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      final String calendar = await enableNew();

      expect(h.phone.writes, contains('createCalendar:Oboje'));
      final FakePhoneEvent copy = await copyFor(dinner.id);
      expect(copy.calendarId, calendar);
      expect(copy.title, 'Dinner');
      expect(copy.url, 'oboje://calendar?event=${dinner.id}');
      expect(
        copy.description,
        endsWith('Oboje · oboje://calendar?event=${dinner.id}'),
      );
      expect(h.service.status.value.enabled, isTrue);
      expect(h.service.status.value.calendarId, calendar);
      expect(
        h.tracked(AnalyticsEvent.phoneCalendarExportToggled).single.props,
        {'on': true},
      );
      expect(h.tracked(AnalyticsEvent.phoneCalendarTargetChosen).single.props, {
        'kind': 'new',
        'account': 'icloud',
      });
      expect(h.tracked(AnalyticsEvent.phoneCalendarPushed).single.props, {
        'created': '1-5',
        'updated': '0',
        'deleted': '0',
      });
    });

    test('never exports the partner\'s "just me" events', () async {
      await h.addByPartner('secret', 'Surprise', personal: true);
      await h.addByPartner('shared', 'Cinema');
      await h.settle();
      final String calendar = await enableNew();

      final List<String> titles = <String>[
        for (final FakePhoneEvent e in h.phone.storedIn(calendar)) e.title,
      ];
      expect(titles, <String>['Cinema']);
    });

    test('adopts copies already in the calendar instead of adding twice '
        '(a reinstall)', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      final String old = h.phone.addOnPhone(
        'work',
        title: 'Dinner',
        start: dinner.startsAt,
        end: dinner.startsAt.add(const Duration(hours: 1)),
        description: 'Oboje · oboje://calendar?event=${dinner.id}',
        url: 'oboje://calendar?event=${dinner.id}',
      );

      expect(
        await h.service.enable(const ExistingCalendar('work')),
        PhoneExportOutcome.done,
      );
      await h.settle();

      expect(h.phone.storedIn('work'), hasLength(1));
      expect((await h.linkOf(dinner.id)).deviceEventId, old);
      expect(h.tracked(AnalyticsEvent.phoneCalendarTargetChosen).single.props, {
        'kind': 'existing',
        'account': 'google',
      });
    });

    test(
      'a calendar that cannot be created sends the user to the picker',
      () async {
        h.phone.failNext['createCalendar'] =
            DeviceCalendarFailureKind.unavailable;
        expect(
          await h.service.enable(const NewObojeCalendar()),
          PhoneExportOutcome.createFailed,
        );
        expect((await h.prefs.read()).exportEnabled, isFalse);
        expect(h.tracked(AnalyticsEvent.phoneCalendarExportToggled), isEmpty);
      },
    );

    test('asks for full access first', () async {
      h.phone.currentAccess = DeviceCalendarAccess.writeOnly;
      expect(
        await h.service.enable(const NewObojeCalendar()),
        PhoneExportOutcome.permission,
      );
      expect(h.phone.writes, isEmpty);
    });

    test('a read-only calendar is refused', () async {
      h.phone.phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(id: 'holidays', name: 'Holidays', readOnly: true),
      ];
      expect(
        await h.service.enable(const ExistingCalendar('holidays')),
        PhoneExportOutcome.calendarUnavailable,
      );
    });
  });

  group('Oboje to phone', () {
    test('an edit in Oboje reaches the phone', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      await enableNew();

      await h.repo.updateEvent(dinner.id, title: 'Dinner at Mia\'s');
      await h.settle();

      expect((await copyFor(dinner.id)).title, 'Dinner at Mia\'s');
    });

    test('a new Oboje event gets a copy; a deleted one loses it', () async {
      await enableNew();
      final Event lunch = await h.add('Lunch');
      await h.settle();
      final String copyId = (await h.linkOf(lunch.id)).deviceEventId;
      expect(h.phone.stored, contains(copyId));

      await h.repo.deleteEvent(lunch.id);
      await h.settle();

      expect(h.phone.stored, isNot(contains(copyId)));
      expect(await h.allLinks(), isEmpty);
    });

    test('a failed write is reported once per stage', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      await enableNew();
      h.phone.failNext['update'] = DeviceCalendarFailureKind.other;

      await h.repo.updateEvent(dinner.id, title: 'Brunch');
      await h.settle();

      expect(h.tracked(AnalyticsEvent.phoneCalendarError).single.props, {
        'stage': 'update',
      });
    });

    test(
      '"pushed" is sent at most once an hour, with the counts since',
      () async {
        final Event dinner = await h.add('Dinner');
        await h.settle();
        await enableNew();
        await h.repo.updateEvent(dinner.id, title: 'One');
        await h.settle();
        expect(h.tracked(AnalyticsEvent.phoneCalendarPushed), hasLength(1));

        h.clock.value = h.clock.value.add(const Duration(minutes: 61));
        await h.repo.updateEvent(dinner.id, title: 'Two');
        await h.settle();

        final List<AnalyticsRecord> pushed = h.tracked(
          AnalyticsEvent.phoneCalendarPushed,
        );
        expect(pushed, hasLength(2));
        expect(pushed.last.props, {
          'created': '0',
          'updated': '1-5',
          'deleted': '0',
        });
      },
    );
  });

  group('phone to Oboje', () {
    test(
      'an edit in the phone reaches Oboje and goes out to the partner',
      () async {
        final Event dinner = await h.add('Dinner');
        await h.settle();
        await enableNew();
        final int outboxBefore = await h.outboxCount();

        (await copyFor(dinner.id))
          ..title = 'Dinner, earlier'
          ..start = dinner.startsAt.subtract(const Duration(hours: 1))
          ..end = dinner.startsAt;
        await h.service.syncNow();
        await h.settle();

        final Event after = (await h.event(dinner.id))!;
        expect(after.title, 'Dinner, earlier');
        expect(
          after.startsAt,
          dinner.startsAt.subtract(const Duration(hours: 1)),
        );
        expect(await h.outboxCount(), greaterThan(outboxBefore));
        expect(h.tracked(AnalyticsEvent.phoneCalendarPulled).single.props, {
          'edits': '1-5',
          'deletes': '0',
        });
      },
    );

    test('no ping-pong after a round trip', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      await enableNew();
      (await copyFor(dinner.id)).title = 'Supper';
      await h.service.syncNow();
      await h.settle();
      final int writes = h.phone.writes.length;
      final int outbox = await h.outboxCount();

      await h.service.syncNow();
      await h.settle();
      await h.service.syncNow();
      await h.settle();

      expect(h.phone.writes.length, writes);
      expect(await h.outboxCount(), outbox);
    });

    test(
      'the user\'s own "just me" event takes edits from the phone',
      () async {
        // Shared events of the partner are editable; personal ones are not
        // exported at all. This one is the user's own personal event.
        final Event mine = await h.add('Gym', personal: true);
        await h.settle();
        await enableNew();
        (await copyFor(mine.id)).title = 'Yoga';
        await h.service.syncNow();
        await h.settle();
        expect((await h.event(mine.id))!.title, 'Yoga');
      },
    );

    test('a deletion in the phone deletes in Oboje, with Undo', () async {
      final Event dinner = await h.add('Dinner');
      await h.add('Lunch');
      await h.add('Cinema');
      await h.settle();
      await enableNew();
      final List<PhoneCalendarDeletion> deleted = <PhoneCalendarDeletion>[];
      h.service.deletions.listen(deleted.add);

      h.phone.stored.remove((await h.linkOf(dinner.id)).deviceEventId);
      await h.service.syncNow();
      await h.settle();

      expect(await h.isDeleted(dinner.id), isTrue);
      expect(deleted.single.title, 'Dinner');
      expect(h.tracked(AnalyticsEvent.phoneCalendarPulled).single.props, {
        'edits': '0',
        'deletes': '1-5',
      });

      await h.service.undoDeletion(dinner.id);
      await h.settle();

      expect(await h.isDeleted(dinner.id), isFalse);
      expect((await copyFor(dinner.id)).title, 'Dinner');
      expect(h.tracked(AnalyticsEvent.phoneCalendarDeleteUndone), hasLength(1));
    });

    test('a copy that moved to another calendar is not a deletion', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      await enableNew();

      (await copyFor(dinner.id)).calendarId = 'work';
      await h.service.syncNow();
      await h.settle();

      expect(await h.isDeleted(dinner.id), isFalse);
    });

    test('a past event whose copy is deleted only forgets the link', () async {
      final Event past = await h.add(
        'Breakfast',
        start: DateTime(2026, 3, 14, 9),
      );
      await h.settle();
      await enableNew();

      h.phone.stored.remove((await h.linkOf(past.id)).deviceEventId);
      await h.service.syncNow();
      await h.settle();

      expect(await h.isDeleted(past.id), isFalse);
    });

    test(
      'many deletions at once pause instead; resuming adds them back',
      () async {
        final List<Event> events = <Event>[
          await h.add('One'),
          await h.add('Two'),
          await h.add('Three'),
        ];
        await h.settle();
        final String calendar = await enableNew();

        for (final FakePhoneEvent e in h.phone.storedIn(calendar)) {
          h.phone.stored.remove(e.eventId);
        }
        await h.service.syncNow();
        await h.settle();

        for (final Event e in events) {
          expect(await h.isDeleted(e.id), isFalse);
        }
        expect(h.service.status.value.paused, PhoneSyncPauseReason.massDelete);
        expect(h.tracked(AnalyticsEvent.phoneCalendarPaused).single.props, {
          'reason': 'mass_delete',
        });

        await h.service.resume();
        await h.settle();

        expect(h.phone.storedIn(calendar), hasLength(3));
        expect(h.service.status.value.paused, isNull);
        expect(h.tracked(AnalyticsEvent.phoneCalendarResumed), hasLength(1));
      },
    );

    test(
      'a calendar deleted in the phone pauses and deletes nothing',
      () async {
        final Event dinner = await h.add('Dinner');
        await h.settle();
        final String calendar = await enableNew();

        h.phone.removeCalendar(calendar);
        await h.service.syncNow();
        await h.settle();

        expect(await h.isDeleted(dinner.id), isFalse);
        expect(
          h.service.status.value.paused,
          PhoneSyncPauseReason.calendarMissing,
        );
        expect(h.tracked(AnalyticsEvent.phoneCalendarPaused).single.props, {
          'reason': 'calendar_missing',
        });
      },
    );

    test('losing calendar access pauses', () async {
      await h.add('Dinner');
      await h.settle();
      await enableNew();

      h.phone.currentAccess = DeviceCalendarAccess.denied;
      await h.service.syncNow();
      await h.settle();

      expect(h.service.status.value.paused, PhoneSyncPauseReason.permission);
      expect(h.tracked(AnalyticsEvent.phoneCalendarPaused).single.props, {
        'reason': 'permission',
      });
    });
  });

  group('Plus', () {
    test('when Plus lapses the sync waits and leaves the copies', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      await enableNew();
      final int writes = h.phone.writes.length;

      h.store.until = h.clock.value.subtract(const Duration(days: 1));
      await h.repo.updateEvent(dinner.id, title: 'Brunch');
      await h.settle();

      expect(h.phone.writes.length, writes);
      expect((await copyFor(dinner.id)).title, 'Dinner');
      expect(h.service.status.value.plusActive, isFalse);

      h.store.until = h.clock.value.add(const Duration(days: 30));
      await h.settle();

      expect((await copyFor(dinner.id)).title, 'Brunch');
    });
  });

  group('cleanup', () {
    test(
      'turning off removes the copies and the empty Oboje calendar',
      () async {
        await h.add('Dinner');
        await h.settle();
        final String calendar = await enableNew();

        await h.service.disable();
        await h.settle();

        expect(h.phone.stored, isEmpty);
        expect(h.phone.writes, contains('deleteCalendar:$calendar'));
        expect(await h.allLinks(), isEmpty);
        expect((await h.prefs.read()).exportEnabled, isFalse);
        expect(
          h.tracked(AnalyticsEvent.phoneCalendarExportToggled).last.props,
          {'on': false},
        );
      },
    );

    test('turning off keeps a calendar the user added events to', () async {
      await h.add('Dinner');
      await h.settle();
      final String calendar = await enableNew();
      h.phone.addOnPhone(
        calendar,
        title: 'Dentist',
        start: DateTime(2026, 3, 18, 9),
        end: DateTime(2026, 3, 18, 10),
      );

      await h.service.disable();
      await h.settle();

      expect(h.phone.writes, isNot(contains('deleteCalendar:$calendar')));
      expect(h.phone.storedIn(calendar).single.title, 'Dentist');
    });

    test('turning off leaves the user\'s own calendar and events', () async {
      await h.add('Dinner');
      await h.settle();
      h.phone.addOnPhone(
        'work',
        title: 'Standup',
        start: DateTime(2026, 3, 16, 9),
        end: DateTime(2026, 3, 16, 10),
      );
      await h.service.enable(const ExistingCalendar('work'));
      await h.settle();
      expect(h.phone.storedIn('work'), hasLength(2));

      await h.service.disable();
      await h.settle();

      expect(h.phone.storedIn('work').single.title, 'Standup');
      expect(h.phone.writes, isNot(contains('deleteCalendar:work')));
    });

    test('signing out removes everything and turns the export off', () async {
      await h.add('Dinner');
      await h.settle();
      final String calendar = await enableNew();

      await h.service.removeAll(signOut: true);

      expect(h.phone.stored, isEmpty);
      expect(h.phone.writes, contains('deleteCalendar:$calendar'));
      expect(await h.allLinks(), isEmpty);
      final DeviceCalendarPrefs prefs = await h.prefs.read();
      expect(prefs.exportEnabled, isFalse);
      expect(prefs.exportCalendarId, isNull);
    });

    test('changing space removes the copies but keeps the export on', () async {
      await h.add('Dinner');
      await h.settle();
      final String calendar = await enableNew();

      await h.service.removeAll(signOut: false);

      expect(h.phone.storedIn(calendar), isEmpty);
      expect(h.phone.writes, isNot(contains('deleteCalendar:$calendar')));
      expect((await h.prefs.read()).exportEnabled, isTrue);
    });

    test('moving to another calendar moves the copies', () async {
      final Event dinner = await h.add('Dinner');
      await h.settle();
      final String calendar = await enableNew();

      await h.service.enable(const ExistingCalendar('work'));
      await h.settle();

      expect(h.phone.storedIn(calendar), isEmpty);
      expect((await copyFor(dinner.id)).calendarId, 'work');
    });
  });
}
