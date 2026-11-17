import 'package:device_calendar_plus/device_calendar_plus.dart' as plugin;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';

import '../domain/device_calendar_source.dart';

/// [DeviceCalendarSource] over `device_calendar_plus` (EventKit on iOS,
/// CalendarContract on Android). Only ever reads; no write method of the
/// plugin is used. `test` uses `FakeDeviceCalendarSource` instead.
@LazySingleton(as: DeviceCalendarSource, env: [Environment.prod])
class PluginDeviceCalendarSource implements DeviceCalendarSource {
  plugin.DeviceCalendar get _api => plugin.DeviceCalendar.instance;

  static DeviceCalendarAccess _map(plugin.CalendarPermissionStatus status) =>
      switch (status) {
        plugin.CalendarPermissionStatus.granted => DeviceCalendarAccess.granted,
        plugin.CalendarPermissionStatus.notDetermined =>
          DeviceCalendarAccess.notAsked,
        plugin.CalendarPermissionStatus.denied ||
        plugin.CalendarPermissionStatus.restricted ||
        plugin.CalendarPermissionStatus.writeOnly =>
          DeviceCalendarAccess.denied,
      };

  @override
  Future<DeviceCalendarAccess> access() async {
    try {
      return _map(await _api.hasPermissions());
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: access failed: $error');
      return DeviceCalendarAccess.denied;
    }
  }

  @override
  Future<DeviceCalendarAccess> requestAccess() async {
    try {
      return _map(await _api.requestPermissions());
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: request failed: $error');
      return DeviceCalendarAccess.denied;
    }
  }

  @override
  Future<List<DeviceCalendarInfo>> calendars() async {
    try {
      final List<plugin.Calendar> all = await _api.listCalendars();
      return <DeviceCalendarInfo>[
        for (final plugin.Calendar c in all)
          if (!c.hidden)
            DeviceCalendarInfo(
              id: c.id,
              name: c.name,
              colorValue: c.color?.toARGB32(),
              accountName: c.accountName,
            ),
      ];
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: calendars failed: $error');
      return const <DeviceCalendarInfo>[];
    }
  }

  @override
  Future<List<DeviceEvent>> events(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  ) async {
    if (calendarIds.isEmpty) return const <DeviceEvent>[];
    try {
      final List<plugin.Calendar> all = await _api.listCalendars();
      final Map<String, plugin.Calendar> byId = <String, plugin.Calendar>{
        for (final plugin.Calendar c in all) c.id: c,
      };
      final List<plugin.Event> raw = await _api.listEvents(
        from,
        to,
        calendarIds: calendarIds.toList(),
      );
      return <DeviceEvent>[
        for (final plugin.Event e in raw)
          DeviceEvent(
            id: e.instanceId,
            calendarId: e.calendarId,
            calendarName: byId[e.calendarId]?.name ?? '',
            title: e.title,
            start: e.startDate,
            end: e.endDate,
            colorValue: (byId[e.calendarId]?.color ?? e.color)?.toARGB32(),
            allDay: e.isAllDay,
            location: e.location,
          ),
      ];
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: events failed: $error');
      return const <DeviceEvent>[];
    }
  }

  @override
  Future<bool> openEvent(DeviceEvent event) async {
    try {
      await _api.showEventModal(event.id);
      return true;
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: open failed: $error');
      return false;
    }
  }

  @override
  Future<void> openSystemSettings() async {
    try {
      await _api.openAppSettings();
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: settings failed: $error');
    }
  }
}
