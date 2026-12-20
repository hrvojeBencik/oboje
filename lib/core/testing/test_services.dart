import '../di/injection.dart';
import '../sync/lifecycle_sync.dart';
import '../sync/sync_engine.dart';
import '../../features/attachments/data/attachment_uploader.dart';
import '../../features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import '../../features/calendar/data/reminder_scheduler.dart';
import '../../features/calendar/presentation/phone_deletion_toasts.dart';
import '../../features/receipts/data/warranty_reminder_scheduler.dart';
import '../../features/finance/data/category_budget_watcher.dart';

/// Stops every background service `SessionCubit` starts once it reaches
/// `SessionState.ready` — [SyncEngine] (whose `pollInterval` timer is the
/// one that trips flutter_test's "pending timer" check), [LifecycleSync],
/// [AttachmentUploader] and [ReminderScheduler] (and the phone calendar
/// sync and its deletion toasts, which `main.dart` starts).
///
/// A widget test that drives `SessionCubit` to `ready` (directly, or via
/// pumping `ObojeApp` and calling `getIt<SessionCubit>().start()`)
/// leaves these running: the test framework tears down the widget tree,
/// but nothing tells the singletons living in [getIt] to stop, so their
/// timers/subscriptions outlive the test.
///
/// Call this as the last thing in the *test body itself* — not in
/// `tearDown`. `flutter_test` asserts there are no pending timers
/// immediately after the `testWidgets` callback returns, and that check
/// runs before any `tearDown` callback does, so stopping these services
/// from `tearDown` is too late to satisfy it (confirmed by running it
/// that way: the assertion still fires). It is still fine — and
/// recommended as a defensive backstop — to also call this from
/// `tearDown` before `getIt.reset()`, since resetting first would drop
/// the registrations this needs to look them up; just don't rely on the
/// `tearDown` call alone.
///
/// Each lookup is guarded by [GetIt.isRegistered] so this is safe to call
/// from a test whose dependency graph doesn't happen to register one of
/// these (or hasn't been configured at all).
Future<void> stopBackgroundServices() async {
  if (getIt.isRegistered<SyncEngine>()) {
    await getIt<SyncEngine>().stop();
  }
  if (getIt.isRegistered<AttachmentUploader>()) {
    await getIt<AttachmentUploader>().stop();
  }
  if (getIt.isRegistered<ReminderScheduler>()) {
    await getIt<ReminderScheduler>().stop();
  }
  if (getIt.isRegistered<WarrantyReminderScheduler>()) {
    await getIt<WarrantyReminderScheduler>().stop();
  }
  if (getIt.isRegistered<CategoryBudgetWatcher>()) {
    await getIt<CategoryBudgetWatcher>().stop();
  }
  if (getIt.isRegistered<LifecycleSync>()) {
    getIt<LifecycleSync>().stop();
  }
  if (getIt.isRegistered<PhoneDeletionToasts>()) {
    await getIt<PhoneDeletionToasts>().stop();
  }
  if (getIt.isRegistered<PhoneCalendarSyncService>()) {
    await getIt<PhoneCalendarSyncService>().stop();
  }
}
