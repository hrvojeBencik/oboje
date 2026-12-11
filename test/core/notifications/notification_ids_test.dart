import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/notifications/notification_ids.dart';
import 'package:oboje_app/features/checkin/domain/checkin_notification.dart';

void main() {
  test('event reminder ids never land in the reserved block', () {
    for (final int hash in <int>[
      0,
      1,
      reservedNotificationIdBase - 1,
      reservedNotificationIdBase,
      0x7fffffff,
      -1,
      checkinNotificationIdBase,
      'some-event-id'.hashCode,
    ]) {
      final int id = eventReminderNotificationId(hash);
      expect(isEventReminderNotificationId(id), isTrue, reason: '$hash');
    }
  });

  test('other features are never mistaken for event reminders', () {
    expect(isEventReminderNotificationId(checkinNotificationIdBase), isFalse);
    expect(isEventReminderNotificationId(warrantyNotificationIdBase), isFalse);
    final int alert = budgetAlertNotificationId('c1_2026-12_80');
    expect(isEventReminderNotificationId(alert), isFalse);
    expect(isWarrantyNotificationId(alert), isFalse);
    expect(isCheckinNotificationId(alert), isFalse);
    expect(
      isWarrantyNotificationId(
        warrantyNotificationIdBase + warrantyNotificationCount - 1,
      ),
      isTrue,
    );
    expect(
      isWarrantyNotificationId(
        warrantyNotificationIdBase + warrantyNotificationCount,
      ),
      isFalse,
    );
  });

  test('stableHash is FNV-1a and stable', () {
    expect(stableHash(''), 0x811c9dc5);
    expect(stableHash('a'), 0xe40c292c);
    expect(
      budgetAlertNotificationId('c1_2026-12_80'),
      budgetAlertNotificationId('c1_2026-12_80'),
    );
  });

  test('budget alert ids are pinned, unique per threshold and stay in the '
      'budget block', () {
    expect(budgetAlertNotificationId('cat_budget_c1_2026-05_80'), 0x7f001e28);
    expect(budgetAlertNotificationId('cat_budget_c1_2026-05_100'), 0x7f001d7b);
    for (int i = 0; i < 2000; i++) {
      final int id = budgetAlertNotificationId('cat_budget_c${i}_2026-05_80');
      expect(id, greaterThanOrEqualTo(budgetAlertNotificationIdBase));
      expect(id, lessThan(budgetAlertNotificationIdBase + 0x1000));
      expect(isWarrantyNotificationId(id), isFalse);
      expect(isCheckinNotificationId(id), isFalse);
    }
  });
}
