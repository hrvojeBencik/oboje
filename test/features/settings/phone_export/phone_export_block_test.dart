import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/settings/presentation/widgets/phone_export/phone_export_block.dart';
import 'package:oboje_app/shared/widgets/app_picker_row.dart';

import '../../../support/plus_test_support.dart';

void main() {
  late FakeDeviceCalendarSource source;
  late FakeDeviceCalendarPrefsStore store;
  final List<AnalyticsRecord> recorded = <AnalyticsRecord>[];

  setUp(() async {
    await configureDependencies(env: Environment.test);
    source = getIt<DeviceCalendarSource>() as FakeDeviceCalendarSource;
    store = getIt<DeviceCalendarPrefsStore>() as FakeDeviceCalendarPrefsStore;
    source
      ..currentAccess = DeviceCalendarAccess.notAsked
      ..phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(
          id: 'g',
          name: 'Personal',
          accountType: 'com.google',
          accountName: 'me@gmail.com',
          isPrimary: true,
        ),
        DeviceCalendarInfo(id: 'hol', name: 'Holidays', readOnly: true),
      ];
    recorded.clear();
    Analytics.debugRecorder = recorded.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    debugDefaultTargetPlatformOverride = null;
    await getIt.reset();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: PhoneExportBlock()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSwitch(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('phoneExportSwitch')));
    await tester.pumpAndSettle();
  }

  AppPickerRow pickerRow(WidgetTester tester, String key) =>
      tester.widget<AppPickerRow>(find.byKey(Key(key)));

  testWidgets('without Plus the switch opens the paywall and asks nothing', (
    tester,
  ) async {
    usePlus(plus: false);
    await pump(tester);
    await tapSwitch(tester);

    expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
    expect(find.byKey(const Key('phoneExportExplainer')), findsNothing);
    expect(source.requestCalls, 0);
  });

  testWidgets('with Plus: explainer, access, then the picker; Android picks '
      'the primary Google calendar', (tester) async {
    usePlus(plus: true);
    await pump(tester);
    await tapSwitch(tester);

    expect(find.byKey(const Key('phoneExportExplainer')), findsOneWidget);
    expect(source.requestCalls, 0, reason: 'nothing asked before Continue');
    await tester.tap(find.byKey(const Key('phoneExportContinue')));
    await tester.pumpAndSettle();

    expect(source.requestCalls, 1);
    expect(find.byKey(const Key('phoneExportPicker')), findsOneWidget);
    expect(find.text('New calendar “Oboje”'), findsOneWidget);
    expect(
      find.textContaining('Not shown in Google Calendar'),
      findsOneWidget,
      reason: 'a new calendar never lives in the Google account',
    );
    expect(find.text('me@gmail.com'), findsOneWidget);
    expect(find.text('Holidays'), findsNothing, reason: 'read-only');
    expect(pickerRow(tester, 'phoneExportTarget:g').selected, isTrue);

    await tester.tap(find.byKey(const Key('phoneExportUse')));
    await tester.pumpAndSettle();

    final DeviceCalendarPrefs prefs = await store.read();
    expect(prefs.exportEnabled, isTrue);
    expect(prefs.exportCalendarId, 'g');
    expect(find.byKey(const Key('phoneExportStatusRow')), findsOneWidget);
    expect(find.text('Calendar: Personal · 0 events'), findsOneWidget);
    expect(
      recorded.where((r) => r.type == AnalyticsEvent.phoneCalendarTargetChosen),
      hasLength(1),
    );
  });

  testWidgets('on iPhone the Google calendar is the first choice, so the '
      'events reach Google Calendar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    usePlus(plus: true);
    source
      ..currentAccess = DeviceCalendarAccess.granted
      ..phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(
          id: 'home',
          name: 'Home',
          accountType: 'caldav',
          accountName: 'iCloud',
          isPrimary: true,
        ),
        DeviceCalendarInfo(
          id: 'ig',
          name: 'me@gmail.com',
          accountType: 'caldav',
          accountName: 'Gmail',
        ),
      ];
    await pump(tester);
    await tapSwitch(tester);
    await tester.tap(find.byKey(const Key('phoneExportContinue')));
    await tester.pumpAndSettle();

    expect(pickerRow(tester, 'phoneExportTarget:ig').selected, isTrue);
    expect(find.textContaining('Not shown in Google Calendar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('phoneExportUse')));
    await tester.pumpAndSettle();

    expect(source.writes, isNot(contains('createCalendar:Oboje')));
    expect((await store.read()).exportCalendarId, 'ig');
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('on iPhone without a Google account a new "Oboje" calendar is '
      'the first choice', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    usePlus(plus: true);
    source
      ..currentAccess = DeviceCalendarAccess.granted
      ..phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(
          id: 'home',
          name: 'Home',
          accountType: 'caldav',
          accountName: 'iCloud',
        ),
      ];
    await pump(tester);
    await tapSwitch(tester);
    await tester.tap(find.byKey(const Key('phoneExportContinue')));
    await tester.pumpAndSettle();

    expect(pickerRow(tester, 'phoneExportNew').selected, isTrue);
    expect(find.text('Only on this phone'), findsNothing);
    expect(find.text("Keeps Oboje's events together"), findsOneWidget);
    await tester.tap(find.byKey(const Key('phoneExportUse')));
    await tester.pumpAndSettle();

    expect(source.writes, contains('createCalendar:Oboje'));
    expect((await store.read()).exportCalendarCreatedByApp, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a calendar the phone cannot create reopens the picker with '
      'an explanation', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    usePlus(plus: true);
    source
      ..currentAccess = DeviceCalendarAccess.granted
      ..phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(id: 'home', name: 'Home', accountName: 'iCloud'),
      ]
      ..failNext['createCalendar'] = DeviceCalendarFailureKind.unavailable;
    await pump(tester);
    await tapSwitch(tester);
    await tester.tap(find.byKey(const Key('phoneExportContinue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('phoneExportUse')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phoneExportCreateFailed')), findsOneWidget);
    expect(find.byKey(const Key('phoneExportNew')), findsNothing);
    expect((await store.read()).exportEnabled, isFalse);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a refused permission explains and offers the settings', (
    tester,
  ) async {
    usePlus(plus: true);
    source.promptAnswer = DeviceCalendarAccess.denied;
    await pump(tester);
    await tapSwitch(tester);
    await tester.tap(find.byKey(const Key('phoneExportContinue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('phoneExportPicker')), findsNothing);
    expect(find.textContaining('needs full access'), findsOneWidget);
  });

  group('while on', () {
    setUp(() {
      source.currentAccess = DeviceCalendarAccess.granted;
    });

    testWidgets('the status row names the calendar and offers Sync now', (
      tester,
    ) async {
      usePlus(plus: true);
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'g',
      );
      await pump(tester);

      expect(find.text('Calendar: Personal · 0 events'), findsOneWidget);
      final Finder syncNow = find.byKey(const Key('phoneExportSyncNow'));
      expect(syncNow, findsOneWidget);
      await tester.tap(syncNow);
      await tester.pumpAndSettle();
    });

    testWidgets('a paused sync explains why and offers to add them back', (
      tester,
    ) async {
      usePlus(plus: true);
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'g',
        exportPausedReason: 'massDelete',
      );
      // The sync as main.dart starts it: the pause is over only once a run
      // has put the missing events back.
      getIt<CurrentPartnership>().set(
        partnershipId: 'p1',
        userId: 'me',
        partnerId: null,
        currency: 'EUR',
      );
      final PhoneCalendarSyncService sync = getIt<PhoneCalendarSyncService>()
        ..start();
      await pump(tester);

      expect(find.byKey(const Key('phoneExportPaused')), findsOneWidget);
      expect(find.textContaining('Nothing was deleted'), findsOneWidget);
      await tester.tap(find.byKey(const Key('phoneExportPausedAction')));
      for (int i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await tester.runAsync(sync.stop);

      expect((await store.read()).exportPausedReason, isNull);
      expect(find.byKey(const Key('phoneExportPaused')), findsNothing);
      expect(
        recorded.where((r) => r.type == AnalyticsEvent.phoneCalendarResumed),
        hasLength(1),
      );
    });

    testWidgets('events in a calendar Google cannot see: says so and moves '
        'them to the Google calendar', (tester) async {
      usePlus(plus: true);
      source.phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(
          id: 'g',
          name: 'Personal',
          accountType: 'com.google',
          accountName: 'me@gmail.com',
          isPrimary: true,
        ),
        DeviceCalendarInfo(
          id: 'oboje',
          name: 'Oboje',
          accountType: 'caldav',
          accountName: 'iCloud',
        ),
      ];
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'oboje',
        exportCalendarCreatedByApp: true,
      );
      await pump(tester);

      expect(find.byKey(const Key('phoneExportNotInGoogle')), findsOneWidget);
      expect(find.textContaining('“Oboje”'), findsOneWidget);

      await tester.tap(find.byKey(const Key('phoneExportMoveToGoogle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('phoneExportPicker')), findsOneWidget);
      expect(pickerRow(tester, 'phoneExportTarget:g').selected, isTrue);

      await tester.tap(find.byKey(const Key('phoneExportUse')));
      for (int i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect((await store.read()).exportCalendarId, 'g');
      expect(find.byKey(const Key('phoneExportNotInGoogle')), findsNothing);
    });

    testWidgets('events already in Google: no notice', (tester) async {
      usePlus(plus: true);
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'g',
      );
      await pump(tester);

      expect(find.text('Calendar: Personal · 0 events'), findsOneWidget);
      expect(find.byKey(const Key('phoneExportNotInGoogle')), findsNothing);
    });

    testWidgets('without Plus it says it is waiting', (tester) async {
      usePlus(plus: false);
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'g',
      );
      await pump(tester);

      expect(
        find.byKey(const Key('phoneExportWaitingForPlus')),
        findsOneWidget,
      );
    });

    testWidgets('without Plus a paused sync says it is waiting, and choosing '
        'another calendar opens the paywall', (tester) async {
      usePlus(plus: false);
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'g',
        exportPausedReason: 'massDelete',
      );
      await pump(tester);

      expect(
        find.byKey(const Key('phoneExportWaitingForPlus')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('phoneExportPaused')), findsNothing);

      await tester.tap(find.byKey(const Key('phoneExportStatusRow')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
      expect(find.byKey(const Key('phoneExportPicker')), findsNothing);
      expect((await store.read()).exportCalendarId, 'g');
    });

    testWidgets('turning it off removes the events', (tester) async {
      usePlus(plus: true);
      store.saved = const DeviceCalendarPrefs(
        exportEnabled: true,
        exportCalendarId: 'g',
      );
      await pump(tester);

      await tester.tap(find.byKey(const Key('phoneExportSwitch')));
      for (int i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect((await store.read()).exportEnabled, isFalse);
      expect(find.byKey(const Key('phoneExportStatusRow')), findsNothing);
      expect(
        find.text("Oboje's events were taken out of your calendar."),
        findsOneWidget,
      );
      expect(
        recorded
            .where((r) => r.type == AnalyticsEvent.phoneCalendarExportToggled)
            .single
            .props,
        {'on': false},
      );
    });
  });
}
