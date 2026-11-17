import 'package:injectable/injectable.dart';

import '../../features/calendar/domain/device_calendar_source.dart';

/// In-memory [DeviceCalendarSource] for [Environment.test]: a scripted
/// phone. Counts what the app asks for so tests can assert that nothing is
/// requested before the user turns the feature on.
@LazySingleton(as: DeviceCalendarSource, env: [Environment.test])
class FakeDeviceCalendarSource implements DeviceCalendarSource {
  /// The current permission.
  DeviceCalendarAccess currentAccess = DeviceCalendarAccess.notAsked;

  /// What the system prompt answers.
  DeviceCalendarAccess promptAnswer = DeviceCalendarAccess.granted;

  List<DeviceCalendarInfo> phoneCalendars = const <DeviceCalendarInfo>[];
  List<DeviceEvent> phoneEvents = const <DeviceEvent>[];

  int accessCalls = 0;
  int requestCalls = 0;
  int calendarsCalls = 0;
  int eventsCalls = 0;
  int settingsOpened = 0;
  final List<String> openedEventIds = <String>[];

  /// Ranges asked for, in order.
  final List<(DateTime, DateTime)> eventRanges = <(DateTime, DateTime)>[];

  @override
  Future<DeviceCalendarAccess> access() async {
    accessCalls++;
    return currentAccess;
  }

  @override
  Future<DeviceCalendarAccess> requestAccess() async {
    requestCalls++;
    if (currentAccess == DeviceCalendarAccess.notAsked) {
      currentAccess = promptAnswer;
    }
    return currentAccess;
  }

  @override
  Future<List<DeviceCalendarInfo>> calendars() async {
    calendarsCalls++;
    return currentAccess == DeviceCalendarAccess.granted
        ? phoneCalendars
        : const <DeviceCalendarInfo>[];
  }

  @override
  Future<List<DeviceEvent>> events(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  ) async {
    eventsCalls++;
    eventRanges.add((from, to));
    if (currentAccess != DeviceCalendarAccess.granted) {
      return const <DeviceEvent>[];
    }
    return <DeviceEvent>[
      for (final DeviceEvent e in phoneEvents)
        if (calendarIds.contains(e.calendarId) &&
            e.start.isBefore(to) &&
            (e.end.isAfter(from) ||
                (e.end == e.start && !e.start.isBefore(from))))
          e,
    ];
  }

  @override
  Future<bool> openEvent(DeviceEvent event) async {
    openedEventIds.add(event.id);
    return true;
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}
