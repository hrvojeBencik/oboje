import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/device_calendar_cubit.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/phone_export_cubit.dart';

import '../../data/phone_sync/phone_sync_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PhoneSyncHarness h;
  late DeviceCalendarCubit device;
  late PhoneExportCubit cubit;

  setUp(() {
    h = PhoneSyncHarness();
    device = DeviceCalendarCubit(h.phone, h.prefs);
  });

  tearDown(() async {
    await cubit.close();
    await device.close();
    await h.dispose();
  });

  Future<void> open() async {
    h.service.start();
    await h.settle();
    cubit = PhoneExportCubit(h.service, h.phone, device);
    await h.settle();
  }

  test('the calendar is named once access is given back', () async {
    h.prefs.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'work',
      exportPausedReason: 'permission',
    );
    h.phone.currentAccess = DeviceCalendarAccess.denied;
    await open();
    expect(cubit.state.calendarName, isNull);

    h.phone.currentAccess = DeviceCalendarAccess.granted;
    await h.service.resume();
    await h.settle();

    expect(cubit.state.status.paused, isNull);
    expect(cubit.state.calendarName, 'Work');
  });

  test('another calendar\'s name is never shown for this one', () async {
    h.prefs.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'work',
    );
    await open();
    expect(cubit.state.calendarName, 'Work');

    h.prefs.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'gone',
    );
    await h.service.refreshStatus();
    await h.settle();

    expect(cubit.state.status.calendarId, 'gone');
    expect(cubit.state.calendarName, isNull);
  });
}
