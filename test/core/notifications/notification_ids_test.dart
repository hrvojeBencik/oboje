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
}
