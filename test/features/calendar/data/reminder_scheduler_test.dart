import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/data/reminder_scheduler.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/checkin/domain/checkin_notification.dart';
import 'package:oboje_app/features/calendar/domain/repositories/events_repository.dart';

class _MockEventsRepository extends Mock implements EventsRepository {}

final DateTime _now = DateTime.utc(2026, 3, 15, 9);

Event _event(
  String id, {
  required DateTime startsAt,
  bool allDay = false,
  int? reminderMinutes,
  String title = 'Event',
  RepeatRule repeatRule = RepeatRule.never,
  DateTime? repeatUntil,
}) => Event(
  id: id,
  title: title,
  startsAt: startsAt,
  allDay: allDay,
  reminderMinutes: reminderMinutes,
  repeatRule: repeatRule,
  repeatUntil: repeatUntil,
  createdBy: 'u1',
  updatedAt: _now,
);

void main() {
  late _MockEventsRepository events;
  late FakeNotificationGateway gateway;
  late StreamController<List<Event>> upcomingController;
  late ReminderScheduler scheduler;

  ReminderScheduler buildScheduler() => ReminderScheduler(
    events,
    gateway,
    FixedClock(_now),
    debounce: const Duration(milliseconds: 5),
  );

  setUp(() {
    events = _MockEventsRepository();
    gateway = FakeNotificationGateway();
    upcomingController = StreamController<List<Event>>.broadcast();
    when(() => events.watchAll()).thenAnswer((_) => upcomingController.stream);
    scheduler = buildScheduler();
  });

  tearDown(() async {
    await scheduler.stop();
    await upcomingController.close();
  });

  /// Lets the debounce `Timer` (5ms) and the `_apply` future settle.
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('schedules only events with a reminder due in the future and within 30 days', () async {
    scheduler.start();
    final due = _event(
      'due',
      startsAt: _now.add(const Duration(hours: 2)),
      reminderMinutes: 60,
    ); // fires in 1h — due
    final noReminder = _event(
      'no-reminder',
      startsAt: _now.add(const Duration(hours: 2)),
    );
    final alreadyPassed = _event(
      'already-passed',
      startsAt: _now.add(const Duration(minutes: 10)),
      reminderMinutes: 60,
    ); // fireAt is 50 minutes ago — not due
    final tooFarOut = _event(
      'too-far',
      startsAt: _now.add(const Duration(days: 31)),
      reminderMinutes: 60,
    ); // fireAt is > 30 days out — not due
    upcomingController.add([due, noReminder, alreadyPassed, tooFarOut]);
    await settle();

    expect(gateway.scheduled, hasLength(1));
    expect(gateway.scheduled.single.payload, 'due');
    expect(gateway.requestPermissionCallCount, 1);
  });

  test('cancels every pending notification before rescheduling', () async {
    scheduler.start();
    upcomingController.add([
      _event(
        'first',
        startsAt: _now.add(const Duration(hours: 2)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();
    expect(gateway.scheduled.map((s) => s.payload), ['first']);

    upcomingController.add([
      _event(
        'second',
        startsAt: _now.add(const Duration(hours: 3)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();

    // 'first' was cancelled, not left scheduled alongside 'second'.
    expect(gateway.scheduled.map((s) => s.payload), ['second']);
  });

  test('leaves the weekly check-in notifications alone', () async {
    final DateTime sunday = DateTime(2026, 3, 22, 19);
    await gateway.schedule(
      id: checkinNotificationIdBase,
      title: 'week',
      body: 'ready',
      at: sunday,
      payload: checkinNotificationPayload,
    );
    scheduler.start();
    upcomingController.add([
      _event(
        'first',
        startsAt: _now.add(const Duration(hours: 2)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();
    upcomingController.add([
      _event(
        'second',
        startsAt: _now.add(const Duration(hours: 3)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();

    expect(gateway.scheduled.map((s) => s.payload), [
      checkinNotificationPayload,
      'second',
    ]);

    // Even when no reminder is left, the check-in stays.
    upcomingController.add(const <Event>[]);
    await settle();
    expect(gateway.scheduled.map((s) => s.payload), [
      checkinNotificationPayload,
    ]);
  });

  test('the same event always maps to the same notification id', () async {
    final event = _event(
      'stable-id',
      startsAt: _now.add(const Duration(hours: 2)),
      reminderMinutes: 60,
    );
    scheduler.start();
    upcomingController.add([event]);
    await settle();
    final firstId = gateway.scheduled.single.id;

    upcomingController.add([event]);
    await settle();
    final secondId = gateway.scheduled.single.id;

    expect(firstId, secondId);
    expect(firstId, event.id.hashCode & 0x7fffffff);
  });

  test('a denied permission request skips scheduling silently', () async {
    gateway.permissionGranted = false;
    scheduler.start();
    upcomingController.add([
      _event(
        'due',
        startsAt: _now.add(const Duration(hours: 2)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();

    expect(gateway.scheduled, isEmpty);
    expect(scheduler.permissionDenied, isTrue);
    expect(gateway.requestPermissionCallCount, 1);

    // Permission is asked at most once per app run — a later pass with
    // more due events doesn't ask again.
    upcomingController.add([
      _event(
        'due2',
        startsAt: _now.add(const Duration(hours: 4)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();
    expect(gateway.requestPermissionCallCount, 1);
    expect(gateway.scheduled, isEmpty);
  });

  test(
    'no due reminders clears anything pending without asking permission',
    () async {
      scheduler.start();
      upcomingController.add([
        _event('no-reminder', startsAt: _now.add(const Duration(hours: 2))),
      ]);
      await settle();

      expect(gateway.scheduled, isEmpty);
      expect(gateway.requestPermissionCallCount, 0);
    },
  );

  test(
    'stop cancels the subscription: later emissions schedule nothing',
    () async {
      scheduler.start();
      await scheduler.stop();

      upcomingController.add([
        _event(
          'after-stop',
          startsAt: _now.add(const Duration(hours: 2)),
          reminderMinutes: 60,
        ),
      ]);
      await settle();

      expect(gateway.scheduled, isEmpty);
    },
  );

  test('reschedule() re-applies the latest events immediately', () async {
    scheduler.start();
    final event = _event(
      'immediate',
      startsAt: _now.add(const Duration(hours: 2)),
      reminderMinutes: 60,
    );
    upcomingController.add([event]);
    await settle();
    expect(gateway.scheduled, hasLength(1));

    // Simulate the gateway losing its schedule (as if the OS had been
    // restarted) — `reschedule()` restores it without a new emission.
    await gateway.cancelAll();
    expect(gateway.scheduled, isEmpty);

    await scheduler.reschedule();
    expect(gateway.scheduled, hasLength(1));
    expect(gateway.scheduled.single.payload, 'immediate');
  });

  test('reschedule() before any emission is a no-op', () async {
    await scheduler.reschedule();
    expect(gateway.scheduled, isEmpty);
    expect(gateway.requestPermissionCallCount, 0);
  });

  group('repeating events', () {
    Event weekly({DateTime? until}) => _event(
      'weekly',
      // The half hour keeps today's reminder in the future where the clocks
      // changed since the first start (New York, 8 March).
      startsAt: _now.add(const Duration(days: -21, hours: 2, minutes: 30)),
      reminderMinutes: 60,
      repeatRule: RepeatRule.weekly,
      repeatUntil: until,
    );

    test('schedules each occurrence in the 30-day window with distinct ids', () async {
      scheduler.start();
      upcomingController.add([weekly()]);
      await settle();

      // First start was 3 weeks ago; occurrences at +0d, +7d, +14d, +21d, +28d
      // (+2h30), reminders 1h before.
      expect(gateway.scheduled, hasLength(5));
      // Weekly steps keep local wall-clock time (tolerate a DST hour).
      for (int i = 0; i < 5; i++) {
        final Duration off = gateway.scheduled[i].at.difference(
          _now.add(Duration(days: 7 * i, hours: 1, minutes: 30)),
        );
        expect(off.inMinutes.abs(), lessThanOrEqualTo(60));
      }
      expect(gateway.scheduled.every((s) => s.payload == 'weekly'), isTrue);
      expect({for (final s in gateway.scheduled) s.id}, hasLength(5));
    });

    test('caps the total number of pending reminders', () async {
      scheduler.start();
      upcomingController.add([
        _event(
          'daily',
          startsAt: _now.add(const Duration(hours: 2)),
          reminderMinutes: 15,
          repeatRule: RepeatRule.daily,
        ),
        _event(
          'daily2',
          startsAt: _now.add(const Duration(hours: 3)),
          reminderMinutes: 15,
          repeatRule: RepeatRule.daily,
        ),
      ]);
      await settle();

      expect(gateway.scheduled, hasLength(40));
    });

    test('re-plan on edit drops reminders of the old rule', () async {
      scheduler.start();
      upcomingController.add([weekly()]);
      await settle();
      expect(gateway.scheduled, hasLength(5));

      upcomingController.add([
        weekly(until: _now.add(const Duration(days: 8))),
      ]);
      await settle();
      expect(gateway.scheduled, hasLength(2));
    });

    test('deleting the series cancels all its reminders', () async {
      scheduler.start();
      upcomingController.add([weekly()]);
      await settle();
      expect(gateway.scheduled, isNotEmpty);

      upcomingController.add(<Event>[]);
      await settle();
      expect(gateway.scheduled, isEmpty);
    });
  });

  test('stop cancels the scheduled reminders but not the check-in', () async {
    await gateway.schedule(
      id: checkinNotificationIdBase,
      title: 'Week',
      body: '',
      at: _now.add(const Duration(days: 2)),
      payload: checkinNotificationPayload,
    );
    scheduler.start();
    upcomingController.add([
      _event(
        'due',
        startsAt: _now.add(const Duration(hours: 2)),
        reminderMinutes: 60,
      ),
    ]);
    await settle();
    expect(gateway.scheduled, hasLength(2));

    await scheduler.stop();
    expect(gateway.scheduled.map((s) => s.id), [checkinNotificationIdBase]);

    // A resume after signing out brings nothing back.
    await scheduler.reschedule();
    expect(gateway.scheduled, hasLength(1));
  });

  group('all-day reminders and calendar-day DST leads', () {
    test('all-day 1-day lead fires at 09:00 the day before across DST without 00:00', () async {
      // EU spring-forward is 2026-03-29; event is all-day on 2026-03-30.
      final ReminderScheduler dstScheduler = ReminderScheduler(
        events,
        gateway,
        FixedClock(DateTime(2026, 3, 25, 10)),
        debounce: const Duration(milliseconds: 5),
      );
      addTearDown(dstScheduler.stop);
      dstScheduler.start();
      upcomingController.add([
        _event(
          'holiday',
          title: 'Holiday',
          startsAt: DateTime(2026, 3, 30),
          allDay: true,
          reminderMinutes: 1440,
        ),
      ]);
      await settle();

      expect(gateway.scheduled, hasLength(1));
      final scheduled = gateway.scheduled.single;
      expect(scheduled.at, DateTime(2026, 3, 29, 9, 0));
      expect(scheduled.body, 'in 1 day · All day');
      expect(scheduled.body, isNot(contains('00:00')));
    });

    test(
      'all-day 1-week lead fires at 09:00 seven calendar days before',
      () async {
        final ReminderScheduler s = ReminderScheduler(
          events,
          gateway,
          FixedClock(DateTime(2026, 3, 15, 10)),
          debounce: const Duration(milliseconds: 5),
        );
        addTearDown(s.stop);
        s.start();
        upcomingController.add([
          _event(
            'trip',
            title: 'Trip',
            startsAt: DateTime(2026, 3, 30),
            allDay: true,
            reminderMinutes: 10080,
          ),
        ]);
        await settle();

        expect(gateway.scheduled, hasLength(1));
        expect(gateway.scheduled.single.at, DateTime(2026, 3, 23, 9, 0));
        expect(gateway.scheduled.single.body, 'in 1 week · All day');
      },
    );

    test(
      'all-day sub-day leads (15 min / 1 hour) fire at 09:00 on the day itself',
      () async {
        // At 08:00 on the day of an all-day event, a 15-min or 1-hour reminder
        // fires at 09:00 today rather than 23:45 / 23:00 the night before.
        final ReminderScheduler s = ReminderScheduler(
          events,
          gateway,
          FixedClock(DateTime(2026, 3, 30, 8, 0)),
          debounce: const Duration(milliseconds: 5),
        );
        addTearDown(s.stop);
        s.start();
        upcomingController.add([
          _event(
            'bday15',
            title: 'Birthday',
            startsAt: DateTime(2026, 3, 30),
            allDay: true,
            reminderMinutes: 15,
          ),
          _event(
            'bday60',
            title: 'Anniversary',
            startsAt: DateTime(2026, 3, 30),
            allDay: true,
            reminderMinutes: 60,
          ),
        ]);
        await settle();

        expect(gateway.scheduled, hasLength(2));
        for (final scheduled in gateway.scheduled) {
          expect(scheduled.at, DateTime(2026, 3, 30, 9, 0));
          expect(scheduled.body, 'Today · All day');
          expect(scheduled.body, isNot(contains('00:00')));
        }
      },
    );

    test(
      'timed 1-day lead keeps local wall-clock hour across DST spring-forward',
      () async {
        // 2026-03-29 10:00 is on EU spring-forward day; 1 calendar day before
        // is 2026-03-28 10:00 (not 09:00 from subtracting 24 hours).
        final ReminderScheduler s = ReminderScheduler(
          events,
          gateway,
          FixedClock(DateTime(2026, 3, 25, 10)),
          debounce: const Duration(milliseconds: 5),
        );
        addTearDown(s.stop);
        s.start();
        upcomingController.add([
          _event(
            'brunch',
            title: 'Brunch',
            startsAt: DateTime(2026, 3, 29, 10, 0),
            reminderMinutes: 1440,
          ),
        ]);
        await settle();

        expect(gateway.scheduled, hasLength(1));
        expect(gateway.scheduled.single.at, DateTime(2026, 3, 28, 10, 0));
        expect(gateway.scheduled.single.body, 'in 1 day · 10:00');
      },
    );
  });
}
