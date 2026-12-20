import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/calendar/presentation/widgets/phone_sync_paused_banner.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  late FakeDeviceCalendarPrefsStore store;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    store = getIt<DeviceCalendarPrefsStore>() as FakeDeviceCalendarPrefsStore;
  });

  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: PhoneSyncPausedBanner()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows why the sync paused, and can be dismissed', (
    tester,
  ) async {
    usePlus(plus: true);
    store.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'cal',
      exportPausedReason: 'calendarMissing',
    );
    await pump(tester);

    expect(find.byKey(const Key('phoneSyncPausedBanner')), findsOneWidget);
    expect(find.text('Calendar sync paused'), findsOneWidget);
    expect(find.textContaining('is gone'), findsOneWidget);

    await tester.tap(find.byKey(const Key('phoneSyncPausedDismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phoneSyncPausedBanner')), findsNothing);
  });

  testWidgets('a later pause shows again after one was dismissed', (
    tester,
  ) async {
    usePlus(plus: true);
    const DeviceCalendarPrefs paused = DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'cal',
      exportPausedReason: 'massDelete',
    );
    store.saved = paused;
    await pump(tester);
    await tester.tap(find.byKey(const Key('phoneSyncPausedDismiss')));
    await tester.pumpAndSettle();

    final PhoneCalendarSyncService sync = getIt<PhoneCalendarSyncService>();
    store.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'cal',
    );
    await tester.runAsync(sync.refreshStatus);
    await tester.pumpAndSettle();
    store.saved = paused;
    await tester.runAsync(sync.refreshStatus);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phoneSyncPausedBanner')), findsOneWidget);
  });

  testWidgets('shows nothing while Plus has lapsed (Settings says why)', (
    tester,
  ) async {
    usePlus(plus: false);
    store.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'cal',
      exportPausedReason: 'calendarMissing',
    );
    await pump(tester);
    expect(find.byKey(const Key('phoneSyncPausedBanner')), findsNothing);
  });

  testWidgets('shows nothing while the sync runs', (tester) async {
    store.saved = const DeviceCalendarPrefs(
      exportEnabled: true,
      exportCalendarId: 'cal',
    );
    await pump(tester);
    expect(find.byKey(const Key('phoneSyncPausedBanner')), findsNothing);
  });
}
