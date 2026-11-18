import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/testing/fake_notification_prefs_repository.dart';
import 'package:twogether_app/core/testing/fake_push_gateway.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/push/domain/notification_prefs_repository.dart';
import 'package:twogether_app/features/push/domain/push_gateway.dart';
import 'package:twogether_app/features/push/domain/push_message.dart';
import 'package:twogether_app/features/settings/presentation/widgets/settings_notifications_section.dart';

void main() {
  late FakeNotificationPrefsRepository prefs;
  late FakePushGateway gateway;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    prefs =
        getIt<NotificationPrefsRepository>() as FakeNotificationPrefsRepository;
    gateway = getIt<PushGateway>() as FakePushGateway;
  });

  tearDown(() async => getIt.reset());

  Future<void> pumpSection(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(child: SettingsNotificationsSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool switchValue(WidgetTester tester, String key) => tester
      .widget<Switch>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(Switch),
        ),
      )
      .value;

  testWidgets('shows the master switch, the four types and quiet hours', (
    tester,
  ) async {
    gateway.permissionState = PushPermission.granted;
    await pumpSection(tester);

    expect(find.text('NOTIFICATIONS'), findsOneWidget);
    expect(find.text('List changes'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Settle up'), findsOneWidget);
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
  });

  testWidgets('a per-type switch is saved to the server prefs', (tester) async {
    gateway.permissionState = PushPermission.granted;
    await pumpSection(tester);

    await tester.tap(find.byKey(const Key('notifExpensesRow')));
    await tester.pumpAndSettle();

    expect(prefs.stored.expenses, isFalse);
    expect(prefs.stored.lists, isTrue);
    expect(switchValue(tester, 'notifExpensesRow'), isFalse);
  });

  testWidgets('the master switch off hides the details and is saved', (
    tester,
  ) async {
    gateway.permissionState = PushPermission.granted;
    await pumpSection(tester);

    await tester.tap(find.byKey(const Key('notifEnabledRow')));
    await tester.pumpAndSettle();

    expect(prefs.stored.enabled, isFalse);
    expect(find.text('List changes'), findsNothing);
  });

  testWidgets('saved prefs are shown after a reopen', (tester) async {
    gateway.permissionState = PushPermission.granted;
    await pumpSection(tester);
    await tester.tap(find.byKey(const Key('notifCalendarRow')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpSection(tester);

    expect(switchValue(tester, 'notifCalendarRow'), isFalse);
  });

  testWidgets(
    'with notifications blocked in the OS the switch is off and explained',
    (tester) async {
      gateway.permissionState = PushPermission.denied;
      await pumpSection(tester);

      expect(switchValue(tester, 'notifEnabledRow'), isFalse);
      expect(find.textContaining('off for Oboje'), findsOneWidget);
      await tester.tap(find.byKey(const Key('notifEnabledRow')));
      await tester.pumpAndSettle();
      expect(prefs.saveCount, 0);
    },
  );
}
