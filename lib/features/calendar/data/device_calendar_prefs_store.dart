import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

const Object _keep = Object();

/// The "Phone calendars" choices on this device: showing the phone's
/// calendars in Oboje, and adding Oboje's events to one of them (the
/// export). Never synced; a different phone starts off.
class DeviceCalendarPrefs {
  const DeviceCalendarPrefs({
    this.enabled = false,
    this.selectedIds,
    this.exportEnabled = false,
    this.exportCalendarId,
    this.exportCalendarCreatedByApp = false,
    this.exportPausedReason,
    this.exportLastSyncAt,
    this.exportReportedAt,
  });

  /// Showing the phone's calendars; off by default.
  final bool enabled;

  /// The calendars to show; `null` until the user has had the chance to
  /// choose (the default selection is then worked out from the phone).
  final Set<String>? selectedIds;

  /// Adding Oboje's events to a phone calendar; off by default.
  final bool exportEnabled;

  /// The phone calendar the events go to.
  final String? exportCalendarId;

  /// Oboje created that calendar (and may delete it when the export is
  /// turned off and it is empty).
  final bool exportCalendarCreatedByApp;

  /// Why the export paused itself (`PhoneSyncPauseReason.name`), `null`
  /// while it runs.
  final String? exportPausedReason;

  /// When the export last finished a run.
  final DateTime? exportLastSyncAt;

  /// When `phone_calendar.pushed` was last sent (at most hourly).
  final DateTime? exportReportedAt;

  DeviceCalendarPrefs copyWith({
    bool? enabled,
    Object? selectedIds = _keep,
    bool? exportEnabled,
    Object? exportCalendarId = _keep,
    bool? exportCalendarCreatedByApp,
    Object? exportPausedReason = _keep,
    Object? exportLastSyncAt = _keep,
    Object? exportReportedAt = _keep,
  }) => DeviceCalendarPrefs(
    enabled: enabled ?? this.enabled,
    selectedIds: identical(selectedIds, _keep)
        ? this.selectedIds
        : selectedIds as Set<String>?,
    exportEnabled: exportEnabled ?? this.exportEnabled,
    exportCalendarId: identical(exportCalendarId, _keep)
        ? this.exportCalendarId
        : exportCalendarId as String?,
    exportCalendarCreatedByApp:
        exportCalendarCreatedByApp ?? this.exportCalendarCreatedByApp,
    exportPausedReason: identical(exportPausedReason, _keep)
        ? this.exportPausedReason
        : exportPausedReason as String?,
    exportLastSyncAt: identical(exportLastSyncAt, _keep)
        ? this.exportLastSyncAt
        : exportLastSyncAt as DateTime?,
    exportReportedAt: identical(exportReportedAt, _keep)
        ? this.exportReportedAt
        : exportReportedAt as DateTime?,
  );

  /// The export switched off, every export field back to its default.
  DeviceCalendarPrefs withoutExport() => DeviceCalendarPrefs(
    enabled: enabled,
    selectedIds: selectedIds,
    exportReportedAt: exportReportedAt,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled,
    'selected': selectedIds?.toList(),
    'exportEnabled': exportEnabled,
    'exportCalendarId': exportCalendarId,
    'exportCreatedByApp': exportCalendarCreatedByApp,
    'exportPaused': exportPausedReason,
    'exportLastSyncAt': exportLastSyncAt?.toUtc().toIso8601String(),
    'exportReportedAt': exportReportedAt?.toUtc().toIso8601String(),
  };

  static DeviceCalendarPrefs fromJson(Map<String, dynamic> json) {
    final Object? ids = json['selected'];
    DateTime? time(Object? v) => v is String ? DateTime.tryParse(v) : null;
    String? text(Object? v) => v is String ? v : null;
    return DeviceCalendarPrefs(
      enabled: json['enabled'] == true,
      selectedIds: ids is List ? ids.whereType<String>().toSet() : null,
      exportEnabled: json['exportEnabled'] == true,
      exportCalendarId: text(json['exportCalendarId']),
      exportCalendarCreatedByApp: json['exportCreatedByApp'] == true,
      exportPausedReason: text(json['exportPaused']),
      exportLastSyncAt: time(json['exportLastSyncAt']),
      exportReportedAt: time(json['exportReportedAt']),
    );
  }
}

/// Persists [DeviceCalendarPrefs] on this device. Like `HapticsStore`, a
/// device preference: never synced, and a different phone starts off.
abstract interface class DeviceCalendarPrefsStore {
  /// The saved choice, off if none was saved or it cannot be read.
  Future<DeviceCalendarPrefs> read();

  Future<void> write(DeviceCalendarPrefs prefs);

  /// Reads, applies [change] and writes, one change at a time, so the
  /// calendar list and the export never overwrite each other's fields.
  /// Returns what was written.
  Future<DeviceCalendarPrefs> update(
    DeviceCalendarPrefs Function(DeviceCalendarPrefs current) change,
  );
}

/// [DeviceCalendarPrefsStore] backed by a small JSON file in the app
/// support directory.
@LazySingleton(as: DeviceCalendarPrefsStore, env: [Environment.prod])
class FileDeviceCalendarPrefsStore implements DeviceCalendarPrefsStore {
  Future<void> _turn = Future<void>.value();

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
      return DeviceCalendarPrefs.fromJson(json);
    } on Exception {
      return const DeviceCalendarPrefs();
    }
  }

  @override
  Future<void> write(DeviceCalendarPrefs prefs) async {
    final File file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(prefs.toJson()), flush: true);
  }

  @override
  Future<DeviceCalendarPrefs> update(
    DeviceCalendarPrefs Function(DeviceCalendarPrefs current) change,
  ) {
    final Completer<DeviceCalendarPrefs> done =
        Completer<DeviceCalendarPrefs>();
    _turn = _turn.then((_) async {
      try {
        final DeviceCalendarPrefs next = change(await read());
        await write(next);
        done.complete(next);
      } catch (error, stack) {
        done.completeError(error, stack);
      }
    });
    return done.future;
  }
}
