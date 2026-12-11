import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_phone_calendars_section.dart';

import '../../support/plus_test_support.dart';

void main() {
  late FakeDeviceCalendarSource source;
  late FakeDeviceCalendarPrefsStore store;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    usePlus(plus: true);
    source = getIt<DeviceCalendarSource>() as FakeDeviceCalendarSource;
    store = getIt<DeviceCalendarPrefsStore>() as FakeDeviceCalendarPrefsStore;
    source.phoneCalendars = const [
      DeviceCalendarInfo(id: 'work', name: 'Work', colorValue: 0xFF3366CC),
      DeviceCalendarInfo(id: 'bd', name: 'Birthdays', colorValue: 0xFFCC6633),
    ];
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SettingsPhoneCalendarsSection()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Switch theSwitch(WidgetTester tester) => tester.widget<Switch>(
    find.byKey(const Key('settingsPhoneCalendarsSwitch')),
  );

  testWidgets('is off by default and shows the screen without asking '
      'for permission', (tester) async {
    await pumpSection(tester);

    expect(find.text('Phone calendars'), findsWidgets);
    expect(theSwitch(tester).value, isFalse);
    expect(source.requestCalls, 0);
    expect(find.text('Work'), findsNothing);
  });

  testWidgets('turning it on asks for permission, then lists the calendars '
      'with colour dots, birthdays ticked', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.byKey(const Key('settingsPhoneCalendarsSwitch')));
    await tester.pumpAndSettle();

    expect(source.requestCalls, 1);
    expect(theSwitch(tester).value, isTrue);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Birthdays'), findsOneWidget);
    expect(find.byKey(const Key('phoneCalendarDot')), findsNWidgets(2));
    final List<Checkbox> boxes = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .toList();
    expect(boxes.map((b) => b.value), [false, true]);
  });

  testWidgets('ticking a calendar is saved on this device', (tester) async {
    await pumpSection(tester);
    await tester.tap(find.byKey(const Key('settingsPhoneCalendarsSwitch')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();

    expect(store.saved.enabled, isTrue);
    expect(store.saved.selectedIds, {'bd', 'work'});
  });

  testWidgets('a refused permission explains calmly and offers the system '
      'settings', (tester) async {
    source.promptAnswer = DeviceCalendarAccess.denied;
    await pumpSection(tester);

    await tester.tap(find.byKey(const Key('settingsPhoneCalendarsSwitch')));
    await tester.pumpAndSettle();

    expect(theSwitch(tester).value, isFalse);
    expect(find.byKey(const Key('settingsPhoneCalendarsDenied')), findsOne);
    expect(find.text('Work'), findsNothing);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(source.settingsOpened, 1);
  });

  testWidgets('a saved choice is restored when the screen opens, without '
      'prompting', (tester) async {
    source.currentAccess = DeviceCalendarAccess.granted;
    store.saved = const DeviceCalendarPrefs(
      enabled: true,
      selectedIds: {'work'},
    );
    await pumpSection(tester);

    expect(theSwitch(tester).value, isTrue);
    expect(
      tester.widgetList<Checkbox>(find.byType(Checkbox)).map((b) => b.value),
      [true, false],
    );
    expect(source.requestCalls, 0);
  });
}
