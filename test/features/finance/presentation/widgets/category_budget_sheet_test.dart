import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/notifications/notification_gateway.dart';
import 'package:oboje_app/core/prefs/budget_alert_prefs_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/categories_screen.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_budget_alerts_row.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  late List<({String type, Map<String, Object?>? props, num? value})> events;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  void usePhoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpCategories(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CategoriesScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('free: tapping Set monthly budget opens the paywall on budgets', (
    tester,
  ) async {
    usePhoneSurface(tester);
    usePlus(plus: false);
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
    });

    await pumpCategories(tester);
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('categoryActionBudget')), findsOneWidget);
    await tester.tap(find.byKey(const Key('categoryActionBudget')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
    await tester.tap(find.byKey(const Key('plusCloseButton')));
    await tester.pumpAndSettle();
    await disposeTree(tester);
  });

  testWidgets('plus: sets and removes a category budget, shows progress bar '
      'and requests notification permission', (tester) async {
    usePhoneSurface(tester);
    usePlus(plus: true);
    late Category groceries;
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      groceries = await repo.addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repo.addCategory(
        name: 'Salary',
        icon: 'wallet',
        color: '#4A6B5D',
        kind: CategoryKind.income,
      );
      await repo.addTransaction(
        amount: 8000,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpCategories(tester);

    // Income category action sheet does not offer Set monthly budget.
    await tester.tap(find.text('Salary'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('categoryActionBudget')), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Expense category: Set budget to €200.
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('categoryActionBudget')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('categoryBudgetRemoveButton')), findsNothing);

    await tester.tap(find.text('2'));
    await tester.tap(find.text('0'));
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('categoryBudgetSaveButton')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(Key('categoryRowBudget:${groceries.id}')),
      findsOneWidget,
    );
    expect(find.text('€80,00 of €200,00'), findsOneWidget);
    final FakeNotificationGateway gateway =
        getIt<NotificationGateway>() as FakeNotificationGateway;
    expect(gateway.requestPermissionCallCount, 1);

    // Reopen and remove the budget.
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('categoryActionBudget')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('categoryBudgetRemoveButton')), findsOneWidget);
    await tester.tap(find.byKey(const Key('categoryBudgetRemoveButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(Key('categoryRowBudget:${groceries.id}')), findsNothing);
    expect(
      events
          .where((e) => e.type == AnalyticsEvent.budgetCategorySet)
          .map((e) => e.props?['action'])
          .toList(),
      equals(<Object?>['set', 'cleared']),
    );

    await disposeTree(tester);
  });

  testWidgets('SettingsBudgetAlertsRow toggles device pref and tracks event', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SettingsBudgetAlertsRow()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Budget alerts'), findsOneWidget);
    final Switch sw = tester.widget<Switch>(find.byType(Switch));
    expect(sw.value, isTrue);

    await tester.tap(find.byKey(const Key('notifBudgetAlertsRow')));
    await tester.pumpAndSettle();
    expect(await getIt<BudgetAlertPrefsStore>().enabled(), isFalse);

    await tester.tap(find.byKey(const Key('notifBudgetAlertsRow')));
    await tester.pumpAndSettle();
    expect(await getIt<BudgetAlertPrefsStore>().enabled(), isTrue);
    expect(
      (getIt<NotificationGateway>() as FakeNotificationGateway)
          .requestPermissionCallCount,
      1,
    );
    expect(
      events.map((e) => (e.type, e.props?['on'])).toList(),
      equals(<(String, Object?)>[
        (AnalyticsEvent.budgetAlertsToggled, false),
        (AnalyticsEvent.budgetAlertsToggled, true),
      ]),
    );
  });
}
