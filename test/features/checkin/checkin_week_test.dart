import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/util/calendar_days.dart';
import 'package:oboje_app/features/checkin/domain/checkin_week.dart';

void main() {
  group('CheckinWeek.reviewing', () {
    test('on a Sunday it is the week ending that day', () {
      // 2026-12-06 is a Sunday.
      final CheckinWeek week = CheckinWeek.reviewing(
        DateTime(2026, 12, 6, 0, 5),
      );
      expect(week.start, DateTime(2026, 11, 30));
      expect(week.end, DateTime(2026, 12, 7));
      expect(week.key, '2026-11-30');
    });

    test('on the Sunday evening it is still that week', () {
      expect(
        CheckinWeek.reviewing(DateTime(2026, 12, 6, 23, 59)).key,
        '2026-11-30',
      );
    });

    test('on the following Monday it is the week that just ended', () {
      final CheckinWeek week = CheckinWeek.reviewing(
        DateTime(2026, 12, 7, 23, 59),
      );
      expect(week.key, '2026-11-30');
      expect(week.aheadStart, DateTime(2026, 12, 7));
      expect(week.aheadEnd, DateTime(2026, 12, 14));
    });

    test('Sunday and the Monday after share one key', () {
      expect(
        CheckinWeek.reviewing(DateTime(2026, 12, 6, 9)).key,
        CheckinWeek.reviewing(DateTime(2026, 12, 7, 20)).key,
      );
      expect(
        CheckinWeek.reviewing(DateTime(2026, 12, 7, 20)).key,
        isNot(CheckinWeek.reviewing(DateTime(2026, 12, 13, 9)).key),
      );
    });

    test('every week of the year runs Monday to Sunday, seven calendar days, '
        'even across a DST change', () {
      for (int day = 0; day < 370; day++) {
        final DateTime now = DateTime(2026, 1, 1 + day, 12);
        final CheckinWeek week = CheckinWeek.reviewing(now);
        expect(week.start.weekday, DateTime.monday, reason: '$now');
        expect(calendarDaysBetween(week.start, week.end), 7, reason: '$now');
        expect(calendarDaysBetween(week.end, week.aheadEnd), 7, reason: '$now');
        expect(week.end.hour, 0, reason: '$now');
        expect(week.start.hour, 0, reason: '$now');
        // The week never lies in the future.
        expect(week.end.isAfter(addCalendarDays(now, 1)), isFalse);
      }
    });

    test('keys are zero padded', () {
      expect(CheckinWeek.reviewing(DateTime(2026, 1, 11)).key, '2026-01-05');
    });
  });

  group('shouldShowCheckinCard', () {
    test('only Sunday and Monday are in the window', () {
      // 2026-12-06 Sunday .. 2026-12-12 Saturday.
      final List<bool> inWindow = [
        for (int d = 6; d <= 12; d++)
          isInCheckinWindow(DateTime(2026, 12, d, 12)),
      ];
      expect(inWindow, [true, true, false, false, false, false, false]);
    });

    test('opens Sunday 00:00 and closes after Monday 23:59', () {
      expect(isInCheckinWindow(DateTime(2026, 12, 5, 23, 59)), isFalse);
      expect(isInCheckinWindow(DateTime(2026, 12, 6)), isTrue);
      expect(isInCheckinWindow(DateTime(2026, 12, 7, 23, 59)), isTrue);
      expect(isInCheckinWindow(DateTime(2026, 12, 8)), isFalse);
    });

    test('shows until the week is finished or dismissed', () {
      final DateTime sunday = DateTime(2026, 12, 6, 10);
      expect(shouldShowCheckinCard(now: sunday), isTrue);
      expect(
        shouldShowCheckinCard(now: sunday, doneWeekKey: '2026-11-23'),
        isTrue,
      );
      expect(
        shouldShowCheckinCard(now: sunday, doneWeekKey: '2026-11-30'),
        isFalse,
      );
    });

    test('finished on Sunday stays hidden on Monday, returns next Sunday', () {
      const String done = '2026-11-30';
      expect(
        shouldShowCheckinCard(now: DateTime(2026, 12, 7, 9), doneWeekKey: done),
        isFalse,
      );
      expect(
        shouldShowCheckinCard(
          now: DateTime(2026, 12, 13, 9),
          doneWeekKey: done,
        ),
        isTrue,
      );
    });

    test('is hidden in midweek regardless', () {
      expect(shouldShowCheckinCard(now: DateTime(2026, 12, 9, 12)), isFalse);
    });
  });

  group('upcomingCheckinTimes', () {
    test('is this Sunday 19:00 when it is still ahead', () {
      final List<DateTime> times = upcomingCheckinTimes(
        DateTime(2026, 12, 3, 9),
        count: 2,
      );
      expect(times, [DateTime(2026, 12, 6, 19), DateTime(2026, 12, 13, 19)]);
    });

    test('skips to next week once Sunday 19:00 has passed', () {
      expect(
        upcomingCheckinTimes(DateTime(2026, 12, 6, 19), count: 1).single,
        DateTime(2026, 12, 13, 19),
      );
      expect(
        upcomingCheckinTimes(DateTime(2026, 12, 6, 18, 59), count: 1).single,
        DateTime(2026, 12, 6, 19),
      );
    });

    test('keeps 19:00 local wall-clock time across DST changes', () {
      final List<DateTime> times = upcomingCheckinTimes(
        DateTime(2026, 3, 20),
        count: 4,
      );
      expect(times, hasLength(4));
      for (final DateTime t in times) {
        expect(t.weekday, DateTime.sunday);
        expect(t.hour, 19);
        expect(t.minute, 0);
      }
    });
  });
}
