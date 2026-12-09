import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/event_occurrences.dart';

Event _event(
  DateTime startsAt, {
  DateTime? endsAt,
  bool allDay = false,
  RepeatRule rule = RepeatRule.never,
  DateTime? until,
}) => Event(
  id: 'e',
  title: 'E',
  startsAt: startsAt,
  endsAt: endsAt,
  allDay: allDay,
  repeatRule: rule,
  repeatUntil: until,
  createdBy: 'u',
  updatedAt: DateTime(2026),
);

List<DateTime> _starts(Event e, DateTime from, DateTime to) => [
  for (final EventOccurrence o in occurrencesInRange(e, from, to)) o.start,
];

void main() {
  group('frequencies', () {
    test('never yields the event once, only when it overlaps', () {
      final Event e = _event(DateTime(2026, 3, 2, 9));
      expect(_starts(e, DateTime(2026, 3, 1), DateTime(2026, 3, 3)), [
        DateTime(2026, 3, 2, 9),
      ]);
      expect(_starts(e, DateTime(2026, 3, 3), DateTime(2026, 4)), isEmpty);
      expect(_starts(e, DateTime(2026), DateTime(2026, 3, 2, 9)), isEmpty);
    });

    test('daily', () {
      final Event e = _event(DateTime(2026, 3, 30, 9), rule: RepeatRule.daily);
      expect(_starts(e, DateTime(2026, 3, 30), DateTime(2026, 4, 3)), [
        DateTime(2026, 3, 30, 9),
        DateTime(2026, 3, 31, 9),
        DateTime(2026, 4, 1, 9),
        DateTime(2026, 4, 2, 9),
      ]);
    });

    test('weekly', () {
      final Event e = _event(DateTime(2026, 3, 2, 9), rule: RepeatRule.weekly);
      expect(_starts(e, DateTime(2026, 3, 10), DateTime(2026, 3, 31)), [
        DateTime(2026, 3, 16, 9),
        DateTime(2026, 3, 23, 9),
        DateTime(2026, 3, 30, 9),
      ]);
    });

    test('every two weeks', () {
      final Event e = _event(
        DateTime(2026, 3, 2, 9),
        rule: RepeatRule.everyTwoWeeks,
      );
      expect(_starts(e, DateTime(2026, 3, 3), DateTime(2026, 5, 1)), [
        DateTime(2026, 3, 16, 9),
        DateTime(2026, 3, 30, 9),
        DateTime(2026, 4, 13, 9),
        DateTime(2026, 4, 27, 9),
      ]);
    });

    test('monthly and yearly', () {
      final Event m = _event(
        DateTime(2026, 1, 15, 8),
        rule: RepeatRule.monthly,
      );
      expect(_starts(m, DateTime(2026, 2), DateTime(2026, 5)), [
        DateTime(2026, 2, 15, 8),
        DateTime(2026, 3, 15, 8),
        DateTime(2026, 4, 15, 8),
      ]);
      final Event y = _event(DateTime(2024, 6, 1), rule: RepeatRule.yearly);
      expect(_starts(y, DateTime(2026), DateTime(2028)), [
        DateTime(2026, 6, 1),
        DateTime(2027, 6, 1),
      ]);
    });
  });

  group('until', () {
    test('is inclusive and compared by calendar day', () {
      final Event e = _event(
        DateTime(2026, 3, 2, 18),
        rule: RepeatRule.weekly,
        until: DateTime(2026, 3, 16),
      );
      expect(_starts(e, DateTime(2026), DateTime(2027)), [
        DateTime(2026, 3, 2, 18),
        DateTime(2026, 3, 9, 18),
        DateTime(2026, 3, 16, 18),
      ]);
    });
  });

  group('clamping', () {
    test('monthly on the 31st clamps, counting from the original day', () {
      final Event e = _event(
        DateTime(2026, 1, 31, 10),
        rule: RepeatRule.monthly,
      );
      expect(_starts(e, DateTime(2026, 2), DateTime(2026, 6)), [
        DateTime(2026, 2, 28, 10),
        DateTime(2026, 3, 31, 10),
        DateTime(2026, 4, 30, 10),
        DateTime(2026, 5, 31, 10),
      ]);
      // Leap year February.
      expect(_starts(e, DateTime(2028, 2), DateTime(2028, 3)), [
        DateTime(2028, 2, 29, 10),
      ]);
    });

    test('yearly on Feb 29 clamps to Feb 28 in common years', () {
      final Event e = _event(
        DateTime(2024, 2, 29),
        allDay: true,
        rule: RepeatRule.yearly,
      );
      expect(_starts(e, DateTime(2024), DateTime(2029)), [
        DateTime(2024, 2, 29),
        DateTime(2025, 2, 28),
        DateTime(2026, 2, 28),
        DateTime(2027, 2, 28),
        DateTime(2028, 2, 29),
      ]);
    });
  });

  group('wall-clock time', () {
    test('is kept across DST changes (spring and autumn)', () {
      // Passes in every zone; it is only a strong check where the machine
      // zone has DST (run with TZ=Europe/Zagreb to see it bite).
      final Event e = _event(
        DateTime(2026, 3, 23, 9, 30),
        endsAt: DateTime(2026, 3, 23, 10, 45),
        rule: RepeatRule.weekly,
      );
      final List<EventOccurrence> occ = occurrencesInRange(
        e,
        DateTime(2026, 3, 20),
        DateTime(2026, 11, 1),
      );
      expect(occ.length, greaterThan(30));
      for (final EventOccurrence o in occ) {
        expect([o.start.hour, o.start.minute], [9, 30], reason: '${o.start}');
        expect([o.end.hour, o.end.minute], [10, 45]);
      }
    });
  });

  group('multi-day', () {
    test('all-day end date is inclusive and covers each day', () {
      final Event e = _event(
        DateTime(2026, 7, 10),
        endsAt: DateTime(2026, 7, 12),
        allDay: true,
      );
      final List<EventOccurrence> occ = occurrencesInRange(
        e,
        DateTime(2026, 7, 12),
        DateTime(2026, 7, 13),
      );
      expect(occ, hasLength(1));
      expect(occ.single.firstDay, DateTime(2026, 7, 10));
      expect(occ.single.lastDay, DateTime(2026, 7, 12));
      expect(occ.single.isMultiDay, isTrue);
      expect(
        occurrencesInRange(e, DateTime(2026, 7, 13), DateTime(2026, 7, 14)),
        isEmpty,
      );
      final Map<DateTime, List<EventOccurrence>> byDay = occurrencesByDay(
        [e],
        DateTime(2026, 7, 9),
        DateTime(2026, 7, 14),
      );
      expect(byDay.keys.toSet(), {
        DateTime(2026, 7, 10),
        DateTime(2026, 7, 11),
        DateTime(2026, 7, 12),
      });
    });

    test('timed event past midnight covers both days; ending at midnight '
        'does not cover the next', () {
      final Event over = _event(
        DateTime(2026, 7, 10, 22),
        endsAt: DateTime(2026, 7, 11, 2),
      );
      expect(
        occurrencesInRange(over, DateTime(2026, 7, 11), DateTime(2026, 7, 12)),
        hasLength(1),
      );
      final Event exact = _event(
        DateTime(2026, 7, 10, 22),
        endsAt: DateTime(2026, 7, 11),
      );
      expect(
        occurrencesInRange(exact, DateTime(2026, 7, 11), DateTime(2026, 7, 12)),
        isEmpty,
      );
      expect(
        occurrencesByDay(
          [exact],
          DateTime(2026, 7, 10),
          DateTime(2026, 7, 12),
        ).keys,
        [DateTime(2026, 7, 10)],
      );
    });

    test(
      'a repeating multi-day series overlaps from the previous occurrence',
      () {
        final Event e = _event(
          DateTime(2026, 1, 30),
          endsAt: DateTime(2026, 2, 1),
          allDay: true,
          rule: RepeatRule.monthly,
        );
        // March's occurrence is 30 Mar - 1 Apr; querying 1 Apr sees it.
        final List<EventOccurrence> occ = occurrencesInRange(
          e,
          DateTime(2026, 4),
          DateTime(2026, 4, 2),
        );
        expect(occ.single.start, DateTime(2026, 3, 30));
        expect(occ.single.toEvent().endsAt, DateTime(2026, 4));
      },
    );
  });

  group('range queries', () {
    test('far-future range starting mid-series is correct and fast', () {
      final Event e = _event(DateTime(2000, 1, 1, 7), rule: RepeatRule.daily);
      final Stopwatch sw = Stopwatch()..start();
      final List<DateTime> starts = _starts(
        e,
        DateTime(2090, 6, 1),
        DateTime(2090, 6, 4),
      );
      sw.stop();
      expect(starts, [
        DateTime(2090, 6, 1, 7),
        DateTime(2090, 6, 2, 7),
        DateTime(2090, 6, 3, 7),
      ]);
      // 33k days of series: iterating from the start would be far slower.
      expect(sw.elapsedMilliseconds, lessThan(50));
    });

    test('mid-series start for each frequency matches a naive walk', () {
      for (final RepeatRule rule in RepeatRule.values) {
        final Event e = _event(DateTime(2020, 1, 31, 12), rule: rule);
        final DateTime from = DateTime(2031, 3, 1);
        final DateTime to = DateTime(2033, 3, 1);
        final List<DateTime> fast = _starts(e, from, to);
        final List<DateTime> naive = [
          for (final EventOccurrence o in occurrencesInRange(
            e,
            DateTime(2019),
            to,
            maxOccurrences: 100000,
          ))
            if (!o.end.isBefore(from) && o.start != o.end ||
                !o.start.isBefore(from))
              o.start,
        ].where((DateTime s) => !s.isBefore(from)).toList();
        expect(fast, naive, reason: rule.name);
      }
    });

    test('never is a no-repeat even with a stale until', () {
      final Event e = _event(DateTime(2026, 3, 2, 9));
      expect(
        occurrencesInRange(e, DateTime(2026), DateTime(2027)),
        hasLength(1),
      );
    });
  });

  group('nextOccurrence', () {
    final Event weekly = _event(
      DateTime(2026, 3, 1, 12),
      rule: RepeatRule.weekly,
    );

    test('picks the next occurrence at or after now', () {
      expect(
        nextOccurrence(weekly, DateTime(2026, 3, 10))!.start,
        DateTime(2026, 3, 15, 12),
      );
      expect(
        nextOccurrence(weekly, DateTime(2026, 3, 15, 12))!.start,
        DateTime(2026, 3, 15, 12),
      );
    });

    test('moves on to the following occurrence after one passes', () {
      expect(
        nextOccurrence(weekly, DateTime(2026, 3, 15, 12, 1))!.start,
        DateTime(2026, 3, 22, 12),
      );
    });

    test('null once the series has ended; one-offs behave as before', () {
      final Event ended = _event(
        DateTime(2026, 3, 1, 12),
        rule: RepeatRule.weekly,
        until: DateTime(2026, 3, 10),
      );
      expect(nextOccurrence(ended, DateTime(2026, 3, 12)), isNull);
      final Event once = _event(DateTime(2026, 3, 20, 9));
      expect(
        nextOccurrence(once, DateTime(2026, 3, 12))!.start,
        DateTime(2026, 3, 20, 9),
      );
      expect(nextOccurrence(once, DateTime(2026, 3, 21)), isNull);
    });

    test('an all-day event happening today is still the next occurrence '
        'later in the day', () {
      final Event todayAllDay = _event(DateTime(2026, 3, 15), allDay: true);
      expect(
        nextOccurrence(todayAllDay, DateTime(2026, 3, 15, 15, 0))?.start,
        DateTime(2026, 3, 15),
      );
      expect(
        nextOccurrence(todayAllDay, DateTime(2026, 3, 16, 0, 0)),
        isNull,
      );
    });
  });
}
