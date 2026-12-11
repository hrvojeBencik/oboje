import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/device_calendar_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeDeviceCalendarSource source;
  late FakeDeviceCalendarPrefsStore store;

  DeviceCalendarCubit build() => DeviceCalendarCubit(source, store);

  setUp(() {
    source = FakeDeviceCalendarSource()
      ..phoneCalendars = const [
        DeviceCalendarInfo(id: 'work', name: 'Work', colorValue: 0xFF3366CC),
        DeviceCalendarInfo(id: 'bd', name: 'Birthdays', colorValue: 0xFFCC6633),
        DeviceCalendarInfo(id: 'home', name: 'Home'),
      ];
    store = FakeDeviceCalendarPrefsStore();
  });

  test('loading never asks the phone for permission and starts off', () async {
    final DeviceCalendarCubit cubit = build();
    await cubit.load();

    expect(cubit.state.enabled, isFalse);
    expect(source.requestCalls, 0);
    expect(source.calendarsCalls, 0);
    expect(source.eventsCalls, 0);
    await cubit.close();
  });

  test('a saved "on" is re-checked quietly, without prompting', () async {
    store.saved = const DeviceCalendarPrefs(enabled: true, selectedIds: {'bd'});
    source.currentAccess = DeviceCalendarAccess.granted;
    final DeviceCalendarCubit cubit = build();
    await cubit.load();

    expect(cubit.state.active, isTrue);
    expect(cubit.state.selectedIds, {'bd'});
    expect(source.requestCalls, 0);
    await cubit.close();
  });

  test('turning it on asks for permission, then lists the calendars with '
      'birthdays preselected', () async {
    final DeviceCalendarCubit cubit = build();
    await cubit.load();

    await cubit.setEnabled(true);

    expect(source.requestCalls, 1);
    expect(cubit.state.enabled, isTrue);
    expect(cubit.state.active, isTrue);
    expect(cubit.state.calendars.map((c) => c.id), ['work', 'bd', 'home']);
    expect(cubit.state.selectedIds, {'bd'});
    expect(store.saved.enabled, isTrue);
    expect(store.saved.selectedIds, {'bd'});
    await cubit.close();
  });

  test(
    'without birthday or holiday calendars every calendar is selected',
    () async {
      source.phoneCalendars = const [
        DeviceCalendarInfo(id: 'work', name: 'Work'),
        DeviceCalendarInfo(id: 'home', name: 'Home'),
      ];
      final DeviceCalendarCubit cubit = build();
      await cubit.setEnabled(true);

      expect(cubit.state.selectedIds, {'work', 'home'});
      await cubit.close();
    },
  );

  test('a refused permission keeps it off and reports blocked', () async {
    source.promptAnswer = DeviceCalendarAccess.denied;
    final DeviceCalendarCubit cubit = build();
    await cubit.load();

    await cubit.setEnabled(true);

    expect(source.requestCalls, 1);
    expect(cubit.state.enabled, isFalse);
    expect(cubit.state.blocked, isTrue);
    expect(cubit.state.calendars, isEmpty);
    expect(store.saved.enabled, isFalse);

    await cubit.openSystemSettings();
    expect(source.settingsOpened, 1);
    await cubit.close();
  });

  test('write-only access after declining the upgrade (iOS) reports '
      'blocked, so Settings offers the system settings', () async {
    source
      ..currentAccess = DeviceCalendarAccess.writeOnly
      ..promptAnswer = DeviceCalendarAccess.writeOnly;
    final DeviceCalendarCubit cubit = build();
    await cubit.load();

    await cubit.setEnabled(true);

    expect(cubit.state.enabled, isFalse);
    expect(cubit.state.access, DeviceCalendarAccess.writeOnly);
    expect(cubit.state.blocked, isTrue);
    await cubit.close();
  });

  test('the calendar selection is persisted and restored', () async {
    final DeviceCalendarCubit cubit = build();
    await cubit.setEnabled(true);
    await cubit.toggleCalendar('work');
    await cubit.toggleCalendar('bd');

    expect(cubit.state.selectedIds, {'work'});
    expect(store.saved.selectedIds, {'work'});
    await cubit.close();

    final DeviceCalendarCubit again = build();
    await again.load();
    expect(again.state.enabled, isTrue);
    expect(again.state.selectedIds, {'work'});
    await again.close();
  });

  test('turning it off keeps the selection for next time', () async {
    final DeviceCalendarCubit cubit = build();
    await cubit.setEnabled(true);
    await cubit.toggleCalendar('work');
    await cubit.setEnabled(false);

    expect(cubit.state.active, isFalse);
    expect(store.saved.enabled, isFalse);
    expect(store.saved.selectedIds, {'bd', 'work'});

    await cubit.setEnabled(true);
    expect(cubit.state.selectedIds, {'bd', 'work'});
    await cubit.close();
  });

  test(
    'deselecting everything is respected, not reset to the default',
    () async {
      final DeviceCalendarCubit cubit = build();
      await cubit.setEnabled(true);
      await cubit.toggleCalendar('bd');
      expect(cubit.state.selectedIds, isEmpty);
      await cubit.close();

      final DeviceCalendarCubit again = build();
      await again.load();
      expect(again.state.selectedIds, isEmpty);
      await again.close();
    },
  );
}
