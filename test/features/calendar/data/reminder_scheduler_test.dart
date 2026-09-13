import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/testing/fake_notification_gateway.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/calendar/data/reminder_scheduler.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/repositories/events_repository.dart';

class _MockEventsRepository extends Mock implements EventsRepository {}

final DateTime _now = DateTime.utc(2026, 3, 15, 9);

Event _event(
  String id, {
  required DateTime startsAt,
  int? reminderMinutes,
  String title = 'Event',
}) => Event(
  id: id,
  title: title,
  startsAt: startsAt,
  reminderMinutes: reminderMinutes,
  createdBy: 'u1',
  updatedAt: _now,
);

void main() {
  setUpAll(() {
    registerFallbackValue(_now);
  });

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
    when(() => events.watchUpcoming(any()))
        .thenAnswer((_) => upcomingController.stream);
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
}
