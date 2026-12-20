import 'package:injectable/injectable.dart';

import '../../features/calendar/data/device_calendar_prefs_store.dart';

/// In-memory [DeviceCalendarPrefsStore] for [Environment.test].
@LazySingleton(as: DeviceCalendarPrefsStore, env: [Environment.test])
class FakeDeviceCalendarPrefsStore implements DeviceCalendarPrefsStore {
  DeviceCalendarPrefs saved = const DeviceCalendarPrefs();

  @override
  Future<DeviceCalendarPrefs> read() async => saved;

  @override
  Future<void> write(DeviceCalendarPrefs prefs) async => saved = prefs;

  @override
  Future<DeviceCalendarPrefs> update(
    DeviceCalendarPrefs Function(DeviceCalendarPrefs current) change,
  ) async => saved = change(saved);
}
