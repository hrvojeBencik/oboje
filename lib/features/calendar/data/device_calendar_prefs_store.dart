import 'dart:convert';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// The "Phone calendars" choice on this device.
class DeviceCalendarPrefs {
  const DeviceCalendarPrefs({this.enabled = false, this.selectedIds});

  /// Off by default.
  final bool enabled;

  /// The calendars to show; `null` until the user has had the chance to
  /// choose (the default selection is then worked out from the phone).
  final Set<String>? selectedIds;
}

/// Persists [DeviceCalendarPrefs] on this device. Like `HapticsStore`, a
/// device preference: never synced, and a different phone starts off.
abstract interface class DeviceCalendarPrefsStore {
  /// The saved choice, off if none was saved or it cannot be read.
  Future<DeviceCalendarPrefs> read();

  Future<void> write(DeviceCalendarPrefs prefs);
}

/// [DeviceCalendarPrefsStore] backed by a small JSON file in the app
/// support directory.
@LazySingleton(as: DeviceCalendarPrefsStore, env: [Environment.prod])
class FileDeviceCalendarPrefsStore implements DeviceCalendarPrefsStore {
  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/phone_calendars.json');
  }

  @override
  Future<DeviceCalendarPrefs> read() async {
    try {
      final File file = await _file();
      if (!await file.exists()) return const DeviceCalendarPrefs();
      final Object? json = jsonDecode(await file.readAsString());
      if (json is! Map<String, dynamic>) return const DeviceCalendarPrefs();
      final Object? ids = json['selected'];
      return DeviceCalendarPrefs(
        enabled: json['enabled'] == true,
        selectedIds: ids is List ? ids.whereType<String>().toSet() : null,
      );
    } on Exception {
      return const DeviceCalendarPrefs();
    }
  }

  @override
  Future<void> write(DeviceCalendarPrefs prefs) async {
    final File file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode(<String, Object?>{
        'enabled': prefs.enabled,
        'selected': prefs.selectedIds?.toList(),
      }),
      flush: true,
    );
  }
}
