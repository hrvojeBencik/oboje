/// Where the app stands with the phone's calendar permission.
enum DeviceCalendarAccess {
  /// Events may be read.
  granted,

  /// Never asked; the system prompt can still be shown.
  notAsked,

  /// Refused (or restricted); only the system settings can change it.
  denied,
}

/// One calendar on the phone (an account's calendar, Birthdays, Holidays...).
class DeviceCalendarInfo {
  const DeviceCalendarInfo({
    required this.id,
    required this.name,
    this.colorValue,
    this.accountName,
  });

  final String id;
  final String name;

  /// ARGB value of the calendar's colour, if it has one.
  final int? colorValue;

  /// The account it belongs to (an email address, "iCloud"...).
  final String? accountName;
}

/// One event read from a phone calendar. Read-only, never stored or synced.
/// Recurring events arrive already expanded, one per occurrence.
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
    this.colorValue,
    this.allDay = false,
    this.location,
  });

  /// Unique per occurrence.
  final String id;
  final String calendarId;
  final String calendarName;
  final String title;
  final DateTime start;
  final DateTime end;
  final int? colorValue;
  final bool allDay;
  final String? location;
}

/// Reads the phone's calendars. The only door to them: the plugin-backed
/// implementation lives in `data/`, tests use `FakeDeviceCalendarSource`.
abstract interface class DeviceCalendarSource {
  /// The current permission, without asking.
  Future<DeviceCalendarAccess> access();

  /// Shows the system prompt (the first time) and returns the outcome.
  Future<DeviceCalendarAccess> requestAccess();

  /// Every readable calendar. Empty without permission.
  Future<List<DeviceCalendarInfo>> calendars();

  /// Events overlapping `[from, to)` in [calendarIds]. Empty without
  /// permission or with no calendars chosen.
  Future<List<DeviceEvent>> events(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  );

  /// Opens the event in the phone's Calendar app. Returns false if it could
  /// not be opened.
  Future<bool> openEvent(DeviceEvent event);

  /// Opens this app's page in the system settings.
  Future<void> openSystemSettings();
}
