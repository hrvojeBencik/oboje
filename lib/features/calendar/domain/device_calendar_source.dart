/// Where the app stands with the phone's calendar permission.
enum DeviceCalendarAccess {
  /// Events may be read and written.
  granted,

  /// Never asked; the system prompt can still be shown.
  notAsked,

  /// Only adding events is allowed (iOS "Add events only"). Oboje needs
  /// full access; [DeviceCalendarSource.requestAccess] asks for the upgrade.
  writeOnly,

  /// Refused (or restricted); only the system settings can change it.
  denied,
}

/// The kind of account a phone calendar belongs to, coarse enough for
/// analytics and for the picker's captions.
enum DeviceCalendarAccount { icloud, google, local, exchange, other }

/// One calendar on the phone (an account's calendar, Birthdays, Holidays...).
class DeviceCalendarInfo {
  const DeviceCalendarInfo({
    required this.id,
    required this.name,
    this.colorValue,
    this.accountName,
    this.accountType,
    this.readOnly = false,
    this.isPrimary = false,
  });

  final String id;
  final String name;

  /// ARGB value of the calendar's colour, if it has one.
  final int? colorValue;

  /// The account it belongs to (an email address, "iCloud"...).
  final String? accountName;

  /// The platform's account type (`caldav`, `local`, `com.google`,
  /// `LOCAL`, `exchange`...), if it reports one.
  final String? accountType;

  /// Events cannot be added (Birthdays, subscribed feeds, holidays).
  final bool readOnly;

  /// The default calendar of its account (or of the phone).
  final bool isPrimary;

  /// [accountType] and [accountName] read as one of the coarse kinds.
  DeviceCalendarAccount get account {
    final String type = (accountType ?? '').toLowerCase();
    final String name = (accountName ?? '').toLowerCase();
    if (type == 'local') return DeviceCalendarAccount.local;
    if (type.contains('exchange')) return DeviceCalendarAccount.exchange;
    // iOS reports a Google account as CalDAV named after the account
    // ("Gmail" by default, or its address).
    if (type == 'com.google' ||
        name == 'gmail' ||
        name == 'google' ||
        name.endsWith('@gmail.com') ||
        name.endsWith('@googlemail.com')) {
      return DeviceCalendarAccount.google;
    }
    if (name.contains('icloud') ||
        type == 'mobileme' ||
        name.endsWith('@me.com') ||
        name.endsWith('@mac.com')) {
      return DeviceCalendarAccount.icloud;
    }
    return DeviceCalendarAccount.other;
  }
}

/// The calendar that best stands for the user's Google account: its
/// primary calendar (Android marks it; on iOS it is the one named after the
/// account or its address), else the account's first writable one. `null` without a
/// Google account on the phone.
DeviceCalendarInfo? googleExportCalendar(List<DeviceCalendarInfo> calendars) {
  final List<DeviceCalendarInfo> google = <DeviceCalendarInfo>[
    for (final DeviceCalendarInfo c in calendars)
      if (!c.readOnly && c.account == DeviceCalendarAccount.google) c,
  ];
  if (google.isEmpty) return null;
  for (final DeviceCalendarInfo c in google) {
    if (c.isPrimary) return c;
  }
  for (final DeviceCalendarInfo c in google) {
    final String name = c.name.toLowerCase();
    final String? account = c.accountName?.toLowerCase();
    if (name == account || name.contains('@')) return c;
  }
  return google.first;
}

/// One event read from a phone calendar. Never stored or synced.
/// [DeviceCalendarSource.events] expands recurring events, one per
/// occurrence; [DeviceCalendarSource.getEvent] returns the event itself.
///
/// [start] and [end] are local wall-clock instants. For an all-day event
/// [start] is local midnight and [end] is the local midnight after the last
/// covered day (exclusive), like `EventOccurrence`.
class DeviceEvent {
  const DeviceEvent({
    required this.id,
    required this.calendarId,
    required this.calendarName,
    required this.title,
    required this.start,
    required this.end,
    String? eventId,
    this.colorValue,
    this.allDay = false,
    this.location,
    this.description,
    this.url,
    this.isRecurring = false,
    this.canceled = false,
  }) : eventId = eventId ?? id;

  /// Unique per occurrence (the plugin's instance id).
  final String id;

  /// The event's own id, shared by every occurrence of a series (the
  /// series id). Equals [id] for a one-off event.
  final String eventId;
  final String calendarId;
  final String calendarName;
  final String title;
  final DateTime start;
  final DateTime end;
  final int? colorValue;
  final bool allDay;
  final String? location;
  final String? description;
  final String? url;
  final bool isRecurring;

  /// The event was cancelled (a cancelled series counts as deleted).
  final bool canceled;
}

/// How a phone event repeats, in the shapes Oboje writes: every
/// [interval] days/weeks/months/years, implied by the start, until the
/// [until] instant (inclusive) or forever.
enum DeviceRepeatFrequency { daily, weekly, monthly, yearly }

class DeviceRepeat {
  const DeviceRepeat(this.frequency, {this.interval = 1, this.until});

  final DeviceRepeatFrequency frequency;
  final int interval;

  /// The last instant an occurrence may start at (`UNTIL`), already in the
  /// shape the platform wants (see `deviceRepeatFor`).
  final DateTime? until;

  @override
  bool operator ==(Object other) =>
      other is DeviceRepeat &&
      other.frequency == frequency &&
      other.interval == interval &&
      other.until == until;

  @override
  int get hashCode => Object.hash(frequency, interval, until);
}

/// What Oboje writes into a phone calendar. [start]/[end] follow
/// [DeviceEvent]'s rules (all-day: local midnights, end exclusive). No
/// reminders: Oboje reminds on its own.
class DeviceEventDraft {
  const DeviceEventDraft({
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.location,
    this.description,
    this.url,
    this.repeat,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final String? location;
  final String? description;
  final String? url;
  final DeviceRepeat? repeat;
}

/// Why a phone calendar call failed.
enum DeviceCalendarFailureKind {
  /// Calendar access is missing (or only write-only).
  permission,

  /// The calendar or event does not exist (any more).
  notFound,

  /// The calendar does not accept changes (or new calendars).
  readOnly,

  /// No calendar store / account is available for this.
  unavailable,

  /// The platform refused the arguments (e.g. a series edit it cannot
  /// express).
  invalid,

  /// Anything else.
  other,
}

/// A phone calendar write or read that failed; thrown by the write side of
/// [DeviceCalendarSource].
class DeviceCalendarFailure implements Exception {
  const DeviceCalendarFailure(this.kind, [this.message = '']);

  final DeviceCalendarFailureKind kind;
  final String message;

  @override
  String toString() => 'DeviceCalendarFailure(${kind.name}): $message';
}

/// The phone's calendars. The only door to them: the plugin-backed
/// implementation lives in `data/`, tests use `FakeDeviceCalendarSource`.
///
/// The read side ([calendars], [events]) never throws and answers empty
/// without permission. The write side and [getEvent] throw a
/// [DeviceCalendarFailure].
abstract interface class DeviceCalendarSource {
  /// The current permission, without asking.
  Future<DeviceCalendarAccess> access();

  /// Asks for full access: shows the system prompt the first time, or the
  /// upgrade prompt when only write-only access is held. Returns the
  /// outcome.
  Future<DeviceCalendarAccess> requestAccess();

  /// Every calendar shown on the phone. Empty without permission.
  Future<List<DeviceCalendarInfo>> calendars();

  /// Events overlapping `[from, to)` in [calendarIds], recurring ones
  /// expanded. Empty without permission or with no calendars chosen.
  Future<List<DeviceEvent>> events(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  );

  /// The event with [eventId] (a series id returns the series), or `null`
  /// if there is none.
  Future<DeviceEvent?> getEvent(String eventId);

  /// Creates a calendar called [name] in the account the platform prefers
  /// for new calendars (iCloud, else this phone) and returns its id.
  Future<String> createCalendar(String name, {int? colorValue});

  /// Deletes the calendar [calendarId] and everything in it.
  Future<void> deleteCalendar(String calendarId);

  /// Creates [draft] in [calendarId] and returns the new event's id (the
  /// series id when it repeats).
  Future<String> createEvent(String calendarId, DeviceEventDraft draft);

  /// Rewrites the one-off event [eventId] to [draft].
  Future<void> updateEvent(String eventId, DeviceEventDraft draft);

  /// Rewrites every occurrence of the series [eventId] to [draft]
  /// (title, place, start, duration and repeat rule).
  Future<void> updateSeries(String eventId, DeviceEventDraft draft);

  /// Deletes the event [eventId]; the whole series when [recurring].
  Future<void> deleteEvent(String eventId, {required bool recurring});

  /// Opens the event in the phone's Calendar app. Returns false if it could
  /// not be opened.
  Future<bool> openEvent(DeviceEvent event);

  /// Opens this app's page in the system settings.
  Future<void> openSystemSettings();
}
