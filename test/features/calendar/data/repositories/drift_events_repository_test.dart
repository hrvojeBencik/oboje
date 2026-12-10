import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/data/repositories/drift_events_repository.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftEventsRepository repository;
  final now = DateTime.utc(2026, 3, 15, 9);

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    repository = DriftEventsRepository(db, current, FixedClock(now));
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'addEvent then watchUpcoming returns it, ordered soonest first',
    () async {
      final later = await repository.addEvent(
        title: 'Flight to Rome',
        startsAt: now.add(const Duration(days: 20)),
      );
      final sooner = await repository.addEvent(
        title: 'Dentist',
        startsAt: now.add(const Duration(days: 1)),
      );

      final upcoming = await repository.watchUpcoming(now).first;

      expect(upcoming.map((e) => e.id), [sooner.id, later.id]);
      expect(upcoming.first.title, 'Dentist');
    },
  );

  test('watchUpcoming excludes events before from', () async {
    await repository.addEvent(
      title: 'Past event',
      startsAt: now.subtract(const Duration(days: 1)),
    );
    final upcomingEvent = await repository.addEvent(
      title: 'Future event',
      startsAt: now.add(const Duration(days: 1)),
    );

    final upcoming = await repository.watchUpcoming(now).first;

    expect(upcoming.map((e) => e.id), [upcomingEvent.id]);
  });

  test(
    'watchPast returns events before the cutoff, most recent first',
    () async {
      final old = await repository.addEvent(
        title: 'Old',
        startsAt: now.subtract(const Duration(days: 10)),
      );
      final recent = await repository.addEvent(
        title: 'Recent',
        startsAt: now.subtract(const Duration(days: 1)),
      );
      await repository.addEvent(
        title: 'Future',
        startsAt: now.add(const Duration(days: 1)),
      );

      final past = await repository.watchPast(now).first;

      expect(past.map((e) => e.id), [recent.id, old.id]);
    },
  );

  test('watchPast caps at limit', () async {
    for (var i = 0; i < 5; i++) {
      await repository.addEvent(
        title: 'e$i',
        startsAt: now.subtract(Duration(days: i + 1)),
      );
    }

    final past = await repository.watchPast(now, limit: 2).first;

    expect(past, hasLength(2));
  });

  test('setPinned then watchPinned reports it; unsetting removes it', () async {
    final event = await repository.addEvent(
      title: 'Anniversary dinner',
      startsAt: now.add(const Duration(days: 12)),
    );

    await repository.setPinned(event.id, true);
    var pinned = await repository.watchPinned().first;
    expect(pinned.map((e) => e.id), [event.id]);

    await repository.setPinned(event.id, false);
    pinned = await repository.watchPinned().first;
    expect(pinned, isEmpty);
  });

  test('updateEvent overwrites fields; clearLocation/clearReminderMinutes '
      'clear them, leaving others untouched', () async {
    final event = await repository.addEvent(
      title: 'Dinner',
      startsAt: now,
      location: 'Ambar',
      reminderMinutes: 60,
    );

    await repository.updateEvent(
      event.id,
      title: 'Dinner with Ana',
      allDay: true,
    );
    var updated = await repository.watchEvent(event.id).first;
    expect(updated?.title, 'Dinner with Ana');
    expect(updated?.allDay, isTrue);
    expect(updated?.location, 'Ambar');
    expect(updated?.reminderMinutes, 60);

    await repository.updateEvent(
      event.id,
      clearLocation: true,
      clearReminderMinutes: true,
    );
    updated = await repository.watchEvent(event.id).first;
    expect(updated?.location, isNull);
    expect(updated?.reminderMinutes, isNull);
    // Unrelated fields are left untouched.
    expect(updated?.title, 'Dinner with Ana');
  });

  test('deleteEvent soft-deletes: watchEvent reports null and it drops '
      'out of watchUpcoming', () async {
    final event = await repository.addEvent(
      title: 'Dentist',
      startsAt: now.add(const Duration(days: 1)),
    );

    await repository.deleteEvent(event.id);

    expect(await repository.watchEvent(event.id).first, isNull);
    expect(await repository.watchUpcoming(now).first, isEmpty);
  });

  test(
    'watchUpcoming keeps a repeating event whose first start has passed',
    () async {
      final series = await repository.addEvent(
        title: 'Standup',
        startsAt: now.subtract(const Duration(days: 30)),
        repeatRule: RepeatRule.weekly,
      );
      await repository.addEvent(
        title: 'Old one-off',
        startsAt: now.subtract(const Duration(days: 30)),
      );

      final upcoming = await repository.watchUpcoming(now).first;
      expect(upcoming.map((e) => e.id), [series.id]);
    },
  );

  test(
    'watchUpcoming keeps an ongoing multi-day event on day 2+ until after endsAt',
    () async {
      final DateTime day1 = DateTime(2026, 12, 10);
      final DateTime day2 = DateTime(2026, 12, 11);
      final DateTime day5 = DateTime(2026, 12, 14);
      final DateTime day6 = DateTime(2026, 12, 15);
      final trip = await repository.addEvent(
        title: 'Vienna trip',
        startsAt: day1,
        endsAt: day5,
        allDay: true,
      );

      expect(
        (await repository.watchUpcoming(day2).first).map((e) => e.id),
        [trip.id],
      );
      expect(
        (await repository.watchUpcoming(day5).first).map((e) => e.id),
        [trip.id],
      );
      expect(await repository.watchUpcoming(day6).first, isEmpty);
    },
  );
}
