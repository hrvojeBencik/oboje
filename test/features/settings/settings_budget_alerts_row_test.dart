import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/notifications/notification_gateway.dart';
import 'package:oboje_app/core/prefs/budget_alert_prefs_store.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/testing/fake_push_gateway.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/push/domain/push_gateway.dart';
import 'package:oboje_app/features/push/domain/push_message.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_notifications_section.dart';

void main() {
  late List<({String type, Map<String, Object?>? props, num? value})> events;
  late FakeNotificationGateway local;
  late BudgetAlertPrefsStore prefs;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    local = getIt<NotificationGateway>() as FakeNotificationGateway;
    prefs = getIt<BudgetAlertPrefsStore>();
    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await getIt.reset();
  });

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

  bool switchValue(WidgetTester tester) => tester
      .widget<Switch>(
        find.descendant(
          of: find.byKey(const Key('notifBudgetAlertsRow')),
          matching: find.byType(Switch),
        ),
      )
      .value;

  List<Object?> toggles() => <Object?>[
    for (final e in events)
      if (e.type == AnalyticsEvent.budgetAlertsToggled) e.props?['on'],
  ];

  testWidgets('is on by default and labelled Budget alerts', (tester) async {
    (getIt<PushGateway>() as FakePushGateway).permissionState =
        PushPermission.granted;
    await pumpSection(tester);
    expect(find.text('Budget alerts'), findsOneWidget);
    expect(switchValue(tester), isTrue);
  });

  testWidgets('shows the saved device setting', (tester) async {
    await prefs.setEnabled(false);
    await pumpSection(tester);
    expect(switchValue(tester), isFalse);
  });

  testWidgets('the row stays when the push master switch is off or blocked, '
      'while the push-only rows go', (tester) async {
    (getIt<PushGateway>() as FakePushGateway).permissionState =
        PushPermission.denied;
    await pumpSection(tester);
    expect(find.byKey(const Key('notifBudgetAlertsRow')), findsOneWidget);
    expect(find.byKey(const Key('notifListsRow')), findsNothing);
    expect(find.byKey(const Key('notifExpensesRow')), findsNothing);
  });

  testWidgets('tapping the row toggles the setting, tracks it and asks for '
      'permission only when turning on', (tester) async {
    await pumpSection(tester);

    await tester.tap(find.byKey(const Key('notifBudgetAlertsRow')));
    await tester.pumpAndSettle();
    expect(await prefs.enabled(), isFalse);
    expect(switchValue(tester), isFalse);
    expect(local.requestPermissionCallCount, 0);

    await tester.tap(find.byKey(const Key('notifBudgetAlertsRow')));
    await tester.pumpAndSettle();
    expect(await prefs.enabled(), isTrue);
    expect(switchValue(tester), isTrue);
    expect(local.requestPermissionCallCount, 1);
    expect(toggles(), <Object?>[false, true]);
  });

  testWidgets('the switch itself toggles too', (tester) async {
    await pumpSection(tester);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('notifBudgetAlertsRow')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(await prefs.enabled(), isFalse);
    expect(toggles(), <Object?>[false]);
  });

  testWidgets('the setting survives reopening Settings', (tester) async {
    await pumpSection(tester);
    await tester.tap(find.byKey(const Key('notifBudgetAlertsRow')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpSection(tester);
    expect(switchValue(tester), isFalse);
  });
}
