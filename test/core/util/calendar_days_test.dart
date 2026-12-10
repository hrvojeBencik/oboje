import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/util/calendar_days.dart';

void main() {
  group('calendarDaysBetween', () {
    test('counts calendar days regardless of time of day', () {
      expect(
        calendarDaysBetween(
          DateTime(2026, 12, 9, 15, 0),
          DateTime(2026, 12, 11, 10, 0),
        ),
        2,
      );
      expect(
        calendarDaysBetween(
          DateTime(2026, 12, 9, 23, 59),
          DateTime(2026, 12, 10, 0, 1),
        ),
        1,
      );
      expect(
        calendarDaysBetween(
          DateTime(2026, 12, 9, 0, 1),
          DateTime(2026, 12, 9, 23, 59),
        ),
        0,
      );
      expect(
        calendarDaysBetween(
          DateTime(2026, 12, 11, 10, 0),
          DateTime(2026, 12, 9, 15, 0),
        ),
        -2,
      );
    });

    test('is exact across spring-forward DST (2026-03-29, 23-hour day)', () {
      expect(
        calendarDaysBetween(
          DateTime(2026, 3, 28, 12),
          DateTime(2026, 3, 29, 12),
        ),
        1,
      );
      expect(
        calendarDaysBetween(
          DateTime(2026, 3, 28, 0),
          DateTime(2026, 3, 30, 0),
        ),
        2,
      );
      expect(
        calendarDaysBetween(
          DateTime(2026, 3, 29, 0),
          DateTime(2026, 3, 30, 0),
        ),
        1,
      );
    });

    test('is exact across fall-back DST (2026-10-25, 25-hour day)', () {
      expect(
        calendarDaysBetween(
          DateTime(2026, 10, 24, 12),
          DateTime(2026, 10, 25, 12),
        ),
        1,
      );
      expect(
        calendarDaysBetween(
          DateTime(2026, 10, 24, 0),
          DateTime(2026, 10, 26, 0),
        ),
        2,
      );
    });

    test('converts UTC instants to local calendar days before diffing', () {
      final DateTime localNow = DateTime(2026, 3, 20, 22, 0);
      final DateTime twoDaysLaterLocal = DateTime(2026, 3, 22, 0, 30);
      expect(
        calendarDaysBetween(localNow, twoDaysLaterLocal.toUtc()),
        2,
      );
      expect(
        calendarDaysBetween(localNow.toUtc(), twoDaysLaterLocal),
        2,
      );
    });
  });

  group('isSameCalendarDay', () {
    test('compares local calendar days including UTC instants', () {
      final DateTime a = DateTime(2026, 3, 21, 0, 15);
      final DateTime b = DateTime(2026, 3, 21, 23, 45);
      expect(isSameCalendarDay(a, b), isTrue);
      expect(isSameCalendarDay(a.toUtc(), b), isTrue);
      expect(isSameCalendarDay(a, DateTime(2026, 3, 22, 0, 0)), isFalse);
    });
  });

  group('addCalendarDays', () {
    test('steps by calendar days across DST transitions', () {
      expect(
        addCalendarDays(DateTime(2026, 3, 30, 0, 30), -1),
        DateTime(2026, 3, 29),
      );
      expect(
        addCalendarDays(DateTime(2026, 3, 28, 23, 30), 1),
        DateTime(2026, 3, 29),
      );
      expect(
        addCalendarDays(DateTime(2026, 10, 25, 0, 30), 1),
        DateTime(2026, 10, 26),
      );
    });
  });
}
