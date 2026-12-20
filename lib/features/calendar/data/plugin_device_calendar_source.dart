import 'package:device_calendar_plus/device_calendar_plus.dart' as plugin;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';

import '../../../core/util/calendar_days.dart';
import '../domain/device_calendar_source.dart';

/// [DeviceCalendarSource] over `device_calendar_plus` (EventKit on iOS,
/// CalendarContract on Android). Reads for Settings > Phone calendars and
/// the agenda; writes only for the export (`PhoneCalendarSyncService`),
/// never into a calendar the user did not pick. `test` uses
/// `FakeDeviceCalendarSource` instead.
@LazySingleton(as: DeviceCalendarSource, env: [Environment.prod])
class PluginDeviceCalendarSource implements DeviceCalendarSource {
  plugin.DeviceCalendar get _api => plugin.DeviceCalendar.instance;

  static DeviceCalendarAccess _map(
    plugin.CalendarPermissionStatus status,
  ) => switch (status) {
    plugin.CalendarPermissionStatus.granted => DeviceCalendarAccess.granted,
    plugin.CalendarPermissionStatus.notDetermined =>
      DeviceCalendarAccess.notAsked,
    plugin.CalendarPermissionStatus.writeOnly => DeviceCalendarAccess.writeOnly,
    plugin.CalendarPermissionStatus.denied ||
    plugin.CalendarPermissionStatus.restricted => DeviceCalendarAccess.denied,
  };

  static DeviceCalendarFailure _failure(Object error) {
    if (error is DeviceCalendarFailure) return error;
    if (error is! plugin.DeviceCalendarException) {
      return DeviceCalendarFailure(DeviceCalendarFailureKind.other, '$error');
    }
    final DeviceCalendarFailureKind kind = switch (error.errorCode) {
      plugin.DeviceCalendarError.permissionDenied ||
      plugin.DeviceCalendarError.permissionsNotDeclared =>
        DeviceCalendarFailureKind.permission,
      plugin.DeviceCalendarError.notFound => DeviceCalendarFailureKind.notFound,
      plugin.DeviceCalendarError.readOnly => DeviceCalendarFailureKind.readOnly,
      plugin.DeviceCalendarError.calendarUnavailable =>
        DeviceCalendarFailureKind.unavailable,
      plugin.DeviceCalendarError.invalidArguments =>
        DeviceCalendarFailureKind.invalid,
      plugin.DeviceCalendarError.operationFailed ||
      plugin.DeviceCalendarError.unknown => DeviceCalendarFailureKind.other,
    };
    return DeviceCalendarFailure(kind, error.message);
  }

  /// Runs a write (or a single read), turning every error into a
  /// [DeviceCalendarFailure].
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ArgumentError catch (error) {
      throw DeviceCalendarFailure(
        DeviceCalendarFailureKind.invalid,
        '${error.message}',
      );
    } catch (error) {
      throw _failure(error);
    }
  }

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
      return _map(
        await _api.requestPermissions(level: plugin.CalendarAccessLevel.full),
      );
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: request failed: $error');
      return DeviceCalendarAccess.denied;
    }
  }

  static DeviceCalendarInfo _info(plugin.Calendar c) => DeviceCalendarInfo(
    id: c.id,
    name: c.name,
    colorValue: c.color?.toARGB32(),
    accountName: c.accountName,
    accountType: c.accountType,
    readOnly: c.readOnly,
    isPrimary: c.isPrimary,
  );

  @override
  Future<List<DeviceCalendarInfo>> calendars() async {
    try {
      final List<plugin.Calendar> all = await _api.listCalendars();
      return <DeviceCalendarInfo>[
        for (final plugin.Calendar c in all)
          if (!c.hidden) _info(c),
      ];
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: calendars failed: $error');
      return const <DeviceCalendarInfo>[];
    }
  }

  static DeviceEvent _event(plugin.Event e, plugin.Calendar? calendar) =>
      DeviceEvent(
        id: e.instanceId,
        eventId: e.eventId,
        calendarId: e.calendarId,
        calendarName: calendar?.name ?? '',
        title: e.title,
        start: e.startDate,
        end: e.endDate,
        colorValue: (calendar?.color ?? e.color)?.toARGB32(),
        allDay: e.isAllDay,
        location: e.location,
        description: e.description,
        url: e.url,
        isRecurring: e.isRecurring,
        canceled: e.status == plugin.EventStatus.canceled,
      );

  @override
  Future<List<DeviceEvent>> events(
    DateTime from,
    DateTime to,
    Set<String> calendarIds,
  ) async {
    if (calendarIds.isEmpty || !to.isAfter(from)) return const <DeviceEvent>[];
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
        for (final plugin.Event e in raw) _event(e, byId[e.calendarId]),
      ];
    } catch (error) {
      debugPrint('PluginDeviceCalendarSource: events failed: $error');
      return const <DeviceEvent>[];
    }
  }

  @override
  Future<DeviceEvent?> getEvent(String eventId) => _guard(() async {
    final plugin.Event? e;
    try {
      e = await _api.getEvent(eventId);
    } on plugin.DeviceCalendarException catch (error) {
      if (error.errorCode == plugin.DeviceCalendarError.notFound) return null;
      rethrow;
    }
    if (e == null) return null;
    return _event(e, null);
  });

  static String _hex(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  Future<String> createCalendar(String name, {int? colorValue}) => _guard(
    () => _api.createCalendar(
      name: name,
      colorHex: colorValue == null ? null : _hex(colorValue),
    ),
  );

  @override
  Future<void> deleteCalendar(String calendarId) =>
      _guard(() => _api.deleteCalendar(calendarId));

  static plugin.RecurrenceRule? _rule(DeviceRepeat? repeat) {
    if (repeat == null) return null;
    final DateTime? until = repeat.until;
    final plugin.RecurrenceEnd? end = until == null
        ? null
        : plugin.UntilEnd(until);
    return switch (repeat.frequency) {
      DeviceRepeatFrequency.daily => plugin.DailyRecurrence(
        interval: repeat.interval,
        end: end,
      ),
      DeviceRepeatFrequency.weekly => plugin.WeeklyRecurrence(
        interval: repeat.interval,
        end: end,
      ),
      DeviceRepeatFrequency.monthly => plugin.MonthlyRecurrence(
        interval: repeat.interval,
        end: end,
      ),
      DeviceRepeatFrequency.yearly => plugin.YearlyRecurrence(
        interval: repeat.interval,
        end: end,
      ),
    };
  }

  static plugin.Patch<String> _text(String? value) => value == null
      ? const plugin.Patch<String>.clear()
      : plugin.Patch<String>.set(value);

  @override
  Future<String> createEvent(String calendarId, DeviceEventDraft draft) =>
      _guard(
        () => _api.createEvent(
          calendarId: calendarId,
          title: draft.title,
          startDate: draft.start,
          endDate: draft.end,
          isAllDay: draft.allDay,
          description: draft.description,
          location: draft.location,
          url: draft.url,
          recurrenceRule: _rule(draft.repeat),
        ),
      );

  @override
  Future<void> updateEvent(String eventId, DeviceEventDraft draft) => _guard(
    () => _api.updateEvent(
      instanceId: eventId,
      title: draft.title,
      startDate: draft.start,
      endDate: draft.end,
      isAllDay: draft.allDay,
      location: _text(draft.location),
      description: draft.description == null
          ? null
          : plugin.Patch<String>.set(draft.description!),
      url: draft.url == null ? null : plugin.Patch<String>.set(draft.url!),
    ),
  );

  @override
  Future<void> updateSeries(String eventId, DeviceEventDraft draft) =>
      _guard(() async {
        final Duration length = draft.allDay
            ? Duration(days: calendarDaysBetween(draft.start, draft.end))
            : Duration(minutes: draft.end.difference(draft.start).inMinutes);
        final plugin.RecurrenceRule? rule = _rule(draft.repeat);
        await _api.updateRecurring(
          eventId,
          plugin.EventSpan.allEvents,
          title: draft.title,
          start: draft.start,
          duration: length,
          isAllDay: draft.allDay,
          location: _text(draft.location),
          description: draft.description == null
              ? null
              : plugin.Patch<String>.set(draft.description!),
          url: draft.url == null ? null : plugin.Patch<String>.set(draft.url!),
          recurrenceRule: rule == null
              ? const plugin.Patch<plugin.RecurrenceRule>.clear()
              : plugin.Patch<plugin.RecurrenceRule>.set(rule),
        );
      });

  @override
  Future<void> deleteEvent(String eventId, {required bool recurring}) => _guard(
    () => recurring
        ? _api.deleteRecurring(eventId, plugin.EventSpan.allEvents)
        : _api.deleteEvent(instanceId: eventId),
  );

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
