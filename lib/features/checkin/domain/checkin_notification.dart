/// Local-notification ids reserved for the weekly check-in: one per upcoming
/// Sunday, at the very top of the positive 32-bit range so they never meet
/// the 31-bit hash ids `ReminderScheduler` gives event reminders in practice,
/// and so the reminder pass can tell them apart and leave them alone.
const int checkinNotificationIdBase = 0x7ffffe00;

/// How many Sundays ahead are kept scheduled (iOS keeps the 64 soonest
/// pending notifications; reminders use at most 40).
const int checkinNotificationCount = 4;

bool isCheckinNotificationId(int id) =>
    id >= checkinNotificationIdBase &&
    id < checkinNotificationIdBase + checkinNotificationCount;

/// Payload of the notification; `NotificationTapRouter` parses it as an
/// `oboje://` link (`DeepLinkParser`).
const String checkinNotificationPayload = 'oboje://checkin';
