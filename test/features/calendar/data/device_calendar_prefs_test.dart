import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';

void main() {
  final DeviceCalendarPrefs full = DeviceCalendarPrefs(
    enabled: true,
    selectedIds: const <String>{'a', 'b'},
    exportEnabled: true,
    exportCalendarId: 'cal',
    exportCalendarCreatedByApp: true,
    exportPausedReason: 'massDelete',
    exportLastSyncAt: DateTime.utc(2026, 3, 15, 12),
    exportReportedAt: DateTime.utc(2026, 3, 15, 11),
  );

  test('round-trips through JSON', () {
    final DeviceCalendarPrefs back = DeviceCalendarPrefs.fromJson(
      full.toJson(),
    );
    expect(back.enabled, isTrue);
    expect(back.selectedIds, {'a', 'b'});
    expect(back.exportEnabled, isTrue);
    expect(back.exportCalendarId, 'cal');
    expect(back.exportCalendarCreatedByApp, isTrue);
    expect(back.exportPausedReason, 'massDelete');
    expect(back.exportLastSyncAt, DateTime.utc(2026, 3, 15, 12));
    expect(back.exportReportedAt, DateTime.utc(2026, 3, 15, 11));
  });

  test('older files without the export read as off', () {
    final DeviceCalendarPrefs old = DeviceCalendarPrefs.fromJson(
      <String, dynamic>{
        'enabled': true,
        'selected': <String>['a'],
      },
    );
    expect(old.enabled, isTrue);
    expect(old.exportEnabled, isFalse);
    expect(old.exportCalendarId, isNull);
  });

  test('copyWith can clear a field; withoutExport keeps the list choice', () {
    expect(full.copyWith(exportPausedReason: null).exportPausedReason, isNull);
    expect(full.copyWith().exportPausedReason, 'massDelete');
    final DeviceCalendarPrefs off = full.withoutExport();
    expect(off.enabled, isTrue);
    expect(off.selectedIds, {'a', 'b'});
    expect(off.exportEnabled, isFalse);
    expect(off.exportCalendarId, isNull);
    expect(off.exportPausedReason, isNull);
  });

  test('update applies changes one after another', () async {
    final FakeDeviceCalendarPrefsStore store = FakeDeviceCalendarPrefsStore();
    await Future.wait(<Future<Object?>>[
      store.update((DeviceCalendarPrefs p) => p.copyWith(enabled: true)),
      store.update(
        (DeviceCalendarPrefs p) => p.copyWith(exportCalendarId: 'cal'),
      ),
    ]);
    final DeviceCalendarPrefs p = await store.read();
    expect(p.enabled, isTrue);
    expect(p.exportCalendarId, 'cal');
  });
}
