/// How the app's local-notification ids are shared out.
///
/// Event reminders (`ReminderScheduler`) use 31-bit hashes folded below
/// [reservedNotificationIdBase]; everything else lives at or above it, in
/// its own small block, so the reminder pass (which cancels and re-plans
/// every reminder) never touches another feature's notifications.
library;

/// The first id that is not an event reminder.
const int reservedNotificationIdBase = 0x7f000000;

/// Warranty reminders: [warrantyNotificationIdBase] + 0..15.
const int warrantyNotificationIdBase = 0x7f000000;

/// How many warranty reminders are kept scheduled at most (iOS keeps the 64
/// soonest pending notifications; reminders use at most 40, check-ins 4).
const int warrantyNotificationCount = 16;

/// Category budget alerts (shown right away): [budgetAlertNotificationIdBase]
/// + a 12-bit hash of the category, month and threshold.
const int budgetAlertNotificationIdBase = 0x7f001000;

/// Whether [id] belongs to an event reminder.
bool isEventReminderNotificationId(int id) =>
    id >= 0 && id < reservedNotificationIdBase;

/// Folds a 31-bit hash into the event-reminder range.
int eventReminderNotificationId(int hash) {
  final int id = hash & 0x7fffffff;
  return id < reservedNotificationIdBase ? id : id - 0x01000000;
}

bool isWarrantyNotificationId(int id) =>
    id >= warrantyNotificationIdBase &&
    id < warrantyNotificationIdBase + warrantyNotificationCount;

/// The id of the alert for [key] (category id, month and threshold).
/// Uses a stable FNV-1a hash, so the id is the same in every app run.
int budgetAlertNotificationId(String key) =>
    budgetAlertNotificationIdBase + (stableHash(key) & 0xfff);

/// 32-bit FNV-1a of [text]'s UTF-16 code units: stable across runs and
/// platforms, unlike `String.hashCode`.
int stableHash(String text) {
  int hash = 0x811c9dc5;
  for (final int unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash;
}
