import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/receipts/domain/warranty_notification.dart';
import 'package:oboje_app/features/receipts/domain/warranty_presets.dart';

void main() {
  group('warranty date presets', () {
    test('adds 1, 2, and 3 calendar years from the expense date', () {
      final DateTime expense = DateTime(2026, 12, 11, 16, 45);
      expect(
        warrantyDateForPreset(expense, WarrantyPreset.oneYear),
        DateTime(2027, 12, 11),
      );
      expect(
        warrantyDateForPreset(expense, WarrantyPreset.twoYears),
        DateTime(2028, 12, 11),
      );
      expect(
        warrantyDateForPreset(expense, WarrantyPreset.threeYears),
        DateTime(2029, 12, 11),
      );
      expect(warrantyDateForPreset(expense, WarrantyPreset.custom), isNull);
    });

    test('clamps leap day when adding years into a non-leap year', () {
      final DateTime leapDay = DateTime(2024, 2, 29);
      expect(addCalendarYears(leapDay, 1), DateTime(2025, 2, 28));
      expect(addCalendarYears(leapDay, 2), DateTime(2026, 2, 28));
      expect(addCalendarYears(leapDay, 3), DateTime(2027, 2, 28));
      expect(addCalendarYears(leapDay, 4), DateTime(2028, 2, 29));
    });

    test('matches 1y/2y/3y presets or falls back to custom', () {
      final DateTime expense = DateTime(2026, 5, 10);
      expect(
        matchingWarrantyPreset(expense, DateTime(2027, 5, 10)),
        WarrantyPreset.oneYear,
      );
      expect(
        matchingWarrantyPreset(expense, DateTime(2028, 5, 10)),
        WarrantyPreset.twoYears,
      );
      expect(
        matchingWarrantyPreset(expense, DateTime(2029, 5, 10)),
        WarrantyPreset.threeYears,
      );
      expect(
        matchingWarrantyPreset(expense, DateTime(2028, 1, 15)),
        WarrantyPreset.custom,
      );
    });

    test('computes whole calendar days left', () {
      final DateTime today = DateTime(2026, 12, 11, 23, 50);
      expect(warrantyDaysLeft(DateTime(2026, 12, 11), today), 0);
      expect(warrantyDaysLeft(DateTime(2026, 12, 12), today), 1);
      expect(warrantyDaysLeft(DateTime(2026, 12, 10), today), -1);
      expect(warrantyDaysLeft(DateTime(2027, 2, 9), today), 60);
    });

    test('friendly time left: days near the end, then months, then years', () {
      expect(warrantyTimeLeft(0), (unit: WarrantyLeftUnit.days, count: 0));
      expect(warrantyTimeLeft(60), (unit: WarrantyLeftUnit.days, count: 60));
      expect(warrantyTimeLeft(61), (unit: WarrantyLeftUnit.months, count: 2));
      expect(warrantyTimeLeft(150), (unit: WarrantyLeftUnit.months, count: 5));
      expect(warrantyTimeLeft(700), (unit: WarrantyLeftUnit.months, count: 23));
      expect(warrantyTimeLeft(731), (unit: WarrantyLeftUnit.years, count: 2));
      expect(warrantyTimeLeft(1096), (unit: WarrantyLeftUnit.years, count: 3));
    });
  });

  group('warranty notification payload', () {
    test('builds and recognises warranty payloads', () {
      final String payload = warrantyNotificationPayload('tx-42');
      expect(payload, 'oboje://receipts?transaction=tx-42&from=warranty');
      expect(isWarrantyNotificationPayload(payload), isTrue);
      expect(
        isWarrantyNotificationPayload('oboje://receipts?transaction=tx-42'),
        isFalse,
      );
      expect(
        isWarrantyNotificationPayload('oboje://calendar?event=e1'),
        isFalse,
      );
      expect(isWarrantyNotificationPayload('event-1'), isFalse);
    });
  });
}
