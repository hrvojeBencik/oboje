import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/push/domain/notification_prefs.dart';
import 'package:twogether_app/features/push/domain/push_message.dart';
import 'package:twogether_app/features/push/presentation/bloc/notification_prefs_cubit.dart';

import 'push_fakes.dart';

void main() {
  late PushHarness h;
  late NotificationPrefsCubit cubit;

  setUp(() {
    h = PushHarness();
    cubit = NotificationPrefsCubit(h.prefs, h.registrar);
  });
  tearDown(() async => cubit.close());

  test('defaults: everything on, quiet hours 22:00 to 07:00', () async {
    await cubit.load();
    final NotificationPrefs prefs = cubit.state.prefs;
    expect(cubit.state.loaded, isTrue);
    expect(prefs.enabled && prefs.lists && prefs.expenses, isTrue);
    expect(prefs.calendar && prefs.settle, isTrue);
    expect(NotificationPrefs.formatTime(prefs.quietStartMinutes), '22:00');
    expect(NotificationPrefs.formatTime(prefs.quietEndMinutes), '07:00');
  });

  test('every change is saved server-side and survives a reload', () async {
    h.gateway.permissionState = PushPermission.granted;
    await cubit.load();
    await cubit.setLists(false);
    await cubit.setExpenses(false);
    await cubit.setCalendar(false);
    await cubit.setSettle(false);
    await cubit.setQuietStart(23 * 60 + 30);
    await cubit.setQuietEnd(6 * 60);

    expect(h.prefs.stored.lists, isFalse);
    expect(h.prefs.stored.expenses, isFalse);
    expect(h.prefs.stored.calendar, isFalse);
    expect(h.prefs.stored.settle, isFalse);
    expect(h.prefs.stored.quietStartMinutes, 23 * 60 + 30);
    expect(h.prefs.stored.quietEndMinutes, 6 * 60);

    final NotificationPrefsCubit again = NotificationPrefsCubit(
      h.prefs,
      h.registrar,
    );
    await again.load();
    expect(again.state.prefs, cubit.state.prefs);
    await again.close();
  });

  test('turning the master switch off is saved', () async {
    h.gateway.permissionState = PushPermission.granted;
    await cubit.load();
    await cubit.setEnabled(false);
    expect(h.prefs.stored.enabled, isFalse);
    await cubit.setEnabled(true);
    expect(h.prefs.stored.enabled, isTrue);
  });

  test('turning it on asks the OS when that has not happened yet', () async {
    await cubit.load();
    await cubit.setEnabled(false);
    await cubit.setEnabled(true);
    expect(h.gateway.requestPermissionCallCount, 1);
    expect(h.tokens.tokens, isNotEmpty);
    expect(cubit.state.systemDenied, isFalse);
  });

  test('a refusing OS keeps the switch off and says why', () async {
    h.gateway.permissionState = PushPermission.denied;
    await cubit.load();
    expect(cubit.state.systemDenied, isTrue);
    await cubit.setEnabled(true);
    expect(cubit.state.systemDenied, isTrue);
    expect(h.prefs.saveCount, 0);
    expect(h.gateway.requestPermissionCallCount, 0);
  });

  test('a failed save keeps the choice for the session', () async {
    h.gateway.permissionState = PushPermission.granted;
    await cubit.load();
    h.prefs.failSaveWith = Exception('offline');
    await cubit.setLists(false);
    expect(cubit.state.prefs.lists, isFalse);
  });

  test('time helpers', () {
    expect(NotificationPrefs.formatTime(7 * 60 + 5), '07:05');
    expect(NotificationPrefs.parseTime('22:00:00'), 22 * 60);
    expect(NotificationPrefs.parseTime('07:30'), 7 * 60 + 30);
  });
}
