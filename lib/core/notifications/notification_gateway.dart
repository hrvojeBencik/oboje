/// Abstraction over the local-notifications plugin so `ReminderScheduler`
/// (`features/calendar/data/reminder_scheduler.dart`) is unit-testable
/// without touching platform channels. `LocalNotificationGateway`
/// (`local_notification_gateway.dart`) wraps `flutter_local_notifications`
/// for [Environment.prod]; `FakeNotificationGateway`
/// (`core/testing/fake_notification_gateway.dart`) records what would have
/// been scheduled for [Environment.test]. Mirrors the `AttachmentStorage`
/// split in `core/sync/attachment_storage.dart`.
abstract class NotificationGateway {
  /// Asks the OS for permission to show notifications. Called lazily by
  /// `ReminderScheduler` the first time there is something to schedule —
  /// never at app launch. Returns whether permission is granted (already
  /// granted, or just granted); `false` if denied or the user dismissed
  /// the prompt.
  Future<bool> requestPermission();

  /// Schedules a single local notification to fire at [at] (assumed to be
  /// in the future). [id] identifies the notification for future
  /// cancellation/replacement; [payload] is handed back verbatim on
  /// [taps] when the user taps it.
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  });

  /// Shows a local notification right away. [channelId] and [channelName]
  /// name the Android notification channel (defaults to the "Budgets"
  /// channel when omitted); [payload] is handed back verbatim on [taps].
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
    String? channelId,
    String? channelName,
  });

  /// Cancels every pending scheduled notification.
  Future<void> cancelAll();

  /// Cancels the pending notification with [id], if there is one.
  Future<void> cancel(int id);

  /// Ids of notifications currently scheduled but not yet delivered.
  Future<List<int>> pendingIds();

  /// Emits a notification's `payload` every time the user taps it —
  /// while the app is running, and once for the notification that cold-
  /// started the app (if any), replayed to the first listener.
  Stream<String> get taps;
}
