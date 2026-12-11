import 'package:injectable/injectable.dart';

import '../../features/calendar/domain/device_calendar_source.dart';
import '../util/calendar_days.dart';

/// One event written into the fake phone (through the write side, or by a
/// test standing in for the user).
class FakePhoneEvent {
  FakePhoneEvent({
    required this.eventId,
    required this.calendarId,
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.location,
    this.description,
    this.url,
    this.repeat,
    this.canceled = false,
  });

  final String eventId;
  String calendarId;
  String title;
  DateTime start;
  DateTime end;
  bool allDay;
  String? location;
  String? description;
  String? url;
  DeviceRepeat? repeat;
  bool canceled;

  bool get isRecurring => repeat != null;
}

/// In-memory [DeviceCalendarSource] for [Environment.test]: a scripted
/// phone that behaves like the plugin. Counts what the app asks for so
/// tests can assert that nothing is requested before the user turns the
/// feature on.
///
/// Two kinds of events: [phoneEvents] are scripted read-only occurrences
/// (other apps' events), and [stored] are events written through the write
/// side (or [addOnPhone]) with plugin-like ids: `ev<n>` per event, and
/// `ev<n>@<millis>` per occurrence of a series. Writes check permission,
/// that the calendar exists and is writable, and that a series is never
/// edited or deleted through the one-off calls.
@LazySingleton(as: DeviceCalendarSource, env: [Environment.test])
class FakeDeviceCalendarSource implements DeviceCalendarSource {
  /// The current permission.
  DeviceCalendarAccess currentAccess = DeviceCalendarAccess.notAsked;

  /// What the system prompt answers.
  DeviceCalendarAccess promptAnswer = DeviceCalendarAccess.granted;

  List<DeviceCalendarInfo> phoneCalendars = const <DeviceCalendarInfo>[];
  List<DeviceEvent> phoneEvents = const <DeviceEvent>[];

  /// Events written into the phone, by event id.
  final Map<String, FakePhoneEvent> stored = <String, FakePhoneEvent>{};

  /// The account a new calendar lands in.
  String newCalendarAccountType = 'caldav';
  String newCalendarAccountName = 'iCloud';

  /// Makes the next call of an operation fail once: keys `create`,
  /// `update`, `series`, `delete`, `get`, `createCalendar`,
  /// `deleteCalendar`.
  final Map<String, DeviceCalendarFailureKind> failNext =
      <String, DeviceCalendarFailureKind>{};

  int accessCalls = 0;
  int requestCalls = 0;
  int calendarsCalls = 0;
  int eventsCalls = 0;
  int getCalls = 0;
  int settingsOpened = 0;
  final List<String> openedEventIds = <String>[];

  /// Every write, in order: `create:<title>`, `update:<id>`,
  /// `series:<id>`, `delete:<id>`, `createCalendar:<name>`,
  /// `deleteCalendar:<id>`.
  final List<String> writes = <String>[];

  /// Ranges asked for, in order.
  final List<(DateTime, DateTime)> eventRanges = <(DateTime, DateTime)>[];

  int _nextId = 1;

  bool get _granted => currentAccess == DeviceCalendarAccess.granted;

  void _check(String op) {
    final DeviceCalendarFailureKind? fail = failNext.remove(op);
    if (fail != null) throw DeviceCalendarFailure(fail, 'scripted');
    if (!_granted) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.permission);
    }
  }

  DeviceCalendarInfo? _calendar(String id) {
    for (final DeviceCalendarInfo c in phoneCalendars) {
      if (c.id == id) return c;
    }
    return null;
  }

  FakePhoneEvent _require(String eventId) {
    final FakePhoneEvent? e = stored[eventId.split('@').first];
    if (e == null || _calendar(e.calendarId) == null) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.notFound);
    }
    return e;
  }

  // Test helpers standing in for the user.

  /// Adds an event as if made in the phone's Calendar app; returns its id.
  String addOnPhone(
    String calendarId, {
    required String title,
    required DateTime start,
    required DateTime end,
    bool allDay = false,
    String? location,
    String? description,
    String? url,
    DeviceRepeat? repeat,
  }) {
    final String id = 'ev${_nextId++}';
    stored[id] = FakePhoneEvent(
      eventId: id,
      calendarId: calendarId,
      title: title,
      start: start,
      end: end,
      allDay: allDay,
      location: location,
      description: description,
      url: url,
      repeat: repeat,
    );
    return id;
  }

  /// Removes the calendar [id] and its events, as if deleted in the phone.
  void removeCalendar(String id) {
    phoneCalendars = <DeviceCalendarInfo>[
      for (final DeviceCalendarInfo c in phoneCalendars)
        if (c.id != id) c,
    ];
    stored.removeWhere((_, FakePhoneEvent e) => e.calendarId == id);
  }

  /// The stored events in [calendarId].
  List<FakePhoneEvent> storedIn(String calendarId) => <FakePhoneEvent>[
    for (final FakePhoneEvent e in stored.values)
      if (e.calendarId == calendarId) e,
  ];

  DeviceEvent _asDevice(FakePhoneEvent e, DateTime start, {String? id}) {
    final Duration length = e.end.difference(e.start);
    return DeviceEvent(
      id: id ?? e.eventId,
      eventId: e.eventId,
      calendarId: e.calendarId,
      calendarName: _calendar(e.calendarId)?.name ?? '',
      colorValue: _calendar(e.calendarId)?.colorValue,
      title: e.title,
      start: start,
      end: e.allDay
          ? DateTime(
              start.year,
              start.month,
              start.day + calendarDaysBetween(e.start, e.end),
            )
          : start.add(length),
      allDay: e.allDay,
      location: e.location,
      description: e.description,
      url: e.url,
      isRecurring: e.isRecurring,
      canceled: e.canceled,
    );
  }

  /// The occurrence starts of [e] before [to] (every one for a one-off).
  Iterable<DateTime> _starts(FakePhoneEvent e, DateTime to) sync* {
    final DeviceRepeat? r = e.repeat;
    if (r == null) {
      yield e.start;
      return;
    }
    final DateTime first = e.start;
    for (int i = 0; i < 5000; i++) {
      final int n = i * r.interval;
      final DateTime s = switch (r.frequency) {
        DeviceRepeatFrequency.daily => DateTime(
          first.year,
          first.month,
          first.day + n,
          first.hour,
          first.minute,
        ),
        DeviceRepeatFrequency.weekly => DateTime(
          first.year,
          first.month,
          first.day + 7 * n,
          first.hour,
          first.minute,
        ),
        DeviceRepeatFrequency.monthly => DateTime(
          first.year,
          first.month + n,
          first.day,
          first.hour,
          first.minute,
        ),
        DeviceRepeatFrequency.yearly => DateTime(
          first.year + n,
          first.month,
          first.day,
          first.hour,
          first.minute,
        ),
      };
      if (!s.isBefore(to)) return;
      final DateTime? until = r.until;
      if (until != null && s.isAfter(until)) return;
      // Like RRULE, a day a month or year does not have is skipped.
      if (r.frequency == DeviceRepeatFrequency.monthly ||
          r.frequency == DeviceRepeatFrequency.yearly) {
        if (s.day != first.day) continue;
      }
      yield s;
    }
  }

  @override
  Future<DeviceCalendarAccess> access() async {
    accessCalls++;
    return currentAccess;
  }

  @override
  Future<DeviceCalendarAccess> requestAccess() async {
    requestCalls++;
    if (currentAccess == DeviceCalendarAccess.notAsked ||
        currentAccess == DeviceCalendarAccess.writeOnly) {
      currentAccess = promptAnswer;
    }
    return currentAccess;
  }

  @override
  Future<List<DeviceCalendarInfo>> calendars() async {
    calendarsCalls++;
    return _granted ? phoneCalendars : const <DeviceCalendarInfo>[];
  }

  @override
  Future<List<DeviceEvent>> events(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  ) async {
    eventsCalls++;
    eventRanges.add((from, to));
    if (!_granted) return const <DeviceEvent>[];
    bool overlaps(DateTime start, DateTime end) =>
        start.isBefore(to) &&
        (end.isAfter(from) || (end == start && !start.isBefore(from)));
    final List<DeviceEvent> found = <DeviceEvent>[
      for (final DeviceEvent e in phoneEvents)
        if (calendarIds.contains(e.calendarId) && overlaps(e.start, e.end)) e,
    ];
    for (final FakePhoneEvent e in stored.values) {
      if (!calendarIds.contains(e.calendarId)) continue;
      if (_calendar(e.calendarId) == null) continue;
      for (final DateTime s in _starts(e, to)) {
        final String id = e.isRecurring
            ? '${e.eventId}@${s.millisecondsSinceEpoch}'
            : e.eventId;
        final DeviceEvent d = _asDevice(e, s, id: id);
        if (overlaps(d.start, d.end)) found.add(d);
      }
    }
    return found;
  }

  @override
  Future<DeviceEvent?> getEvent(String eventId) async {
    getCalls++;
    _check('get');
    final String id = eventId.split('@').first;
    final FakePhoneEvent? e = stored[id];
    if (e != null) {
      if (_calendar(e.calendarId) == null) return null;
      return _asDevice(e, e.start);
    }
    for (final DeviceEvent d in phoneEvents) {
      if (d.eventId == id || d.id == eventId) return d;
    }
    return null;
  }

  @override
  Future<String> createCalendar(String name, {int? colorValue}) async {
    _check('createCalendar');
    writes.add('createCalendar:$name');
    final String id = 'cal${_nextId++}';
    phoneCalendars = <DeviceCalendarInfo>[
      ...phoneCalendars,
      DeviceCalendarInfo(
        id: id,
        name: name,
        colorValue: colorValue,
        accountType: newCalendarAccountType,
        accountName: newCalendarAccountName,
      ),
    ];
    return id;
  }

  @override
  Future<void> deleteCalendar(String calendarId) async {
    _check('deleteCalendar');
    final DeviceCalendarInfo? c = _calendar(calendarId);
    if (c == null) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.notFound);
    }
    if (c.readOnly) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.readOnly);
    }
    writes.add('deleteCalendar:$calendarId');
    removeCalendar(calendarId);
  }

  @override
  Future<String> createEvent(String calendarId, DeviceEventDraft draft) async {
    _check('create');
    final DeviceCalendarInfo? c = _calendar(calendarId);
    if (c == null) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.notFound);
    }
    if (c.readOnly) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.readOnly);
    }
    writes.add('create:${draft.title}');
    return addOnPhone(
      calendarId,
      title: draft.title,
      start: draft.start,
      end: draft.end,
      allDay: draft.allDay,
      location: draft.location,
      description: draft.description,
      url: draft.url,
      repeat: draft.repeat,
    );
  }

  void _apply(FakePhoneEvent e, DeviceEventDraft draft) {
    e
      ..title = draft.title
      ..start = draft.start
      ..end = draft.end
      ..allDay = draft.allDay
      ..location = draft.location;
    if (draft.description != null) e.description = draft.description;
    if (draft.url != null) e.url = draft.url;
  }

  @override
  Future<void> updateEvent(String eventId, DeviceEventDraft draft) async {
    _check('update');
    final FakePhoneEvent e = _require(eventId);
    if (e.isRecurring && !eventId.contains('@')) {
      // The plugin refuses a bare series id here.
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.invalid);
    }
    writes.add('update:$eventId');
    _apply(e, draft);
  }

  @override
  Future<void> updateSeries(String eventId, DeviceEventDraft draft) async {
    _check('series');
    final FakePhoneEvent e = _require(eventId);
    writes.add('series:$eventId');
    _apply(e, draft);
    e.repeat = draft.repeat;
  }

  @override
  Future<void> deleteEvent(String eventId, {required bool recurring}) async {
    _check('delete');
    final FakePhoneEvent e = _require(eventId);
    if (e.isRecurring && !recurring) {
      throw const DeviceCalendarFailure(DeviceCalendarFailureKind.invalid);
    }
    writes.add('delete:$eventId');
    stored.remove(e.eventId);
  }

  @override
  Future<bool> openEvent(DeviceEvent event) async {
    openedEventIds.add(event.id);
    return true;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}
