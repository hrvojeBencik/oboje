import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/widgets/recurring_entry_card.dart';

/// A minimal two-route stack, as in `finance_funds_navigation_test.dart`,
/// so the card's real `context.router.push(RecurringRoute())` runs.
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: FinanceRoute.page, initial: true),
    AutoRoute(page: RecurringRoute.page),
  ];
}

DateTime _inDays(int days) {
  final DateTime now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days);
}

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> pumpMoney(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _TestRouter().config(),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('with no rules it invites adding one and opens Recurring', (
    tester,
  ) async {
    await pumpMoney(tester);

    final Finder card = find.byKey(const Key('recurringEntry'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('Recurring')),
      findsOneWidget,
    );
    expect(find.text('Add rent, subscriptions…'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNothing);

    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.text('No recurring rules yet'), findsOneWidget);
    expect(find.byType(RecurringEntryCard), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('with rules it counts the active ones and shows the next '
      'charge with its day and amount', (tester) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category rent = await repository.addCategory(
        name: 'Rent',
        icon: 'home',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repository.addRule(
        amount: 50000,
        type: TransactionType.expense,
        categoryId: rent.id,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: _inDays(3),
      );
      await repository.addRule(
        amount: 1299,
        type: TransactionType.expense,
        categoryId: rent.id,
        paidBy: Payer.shared,
        note: 'Netflix',
        frequency: Frequency.monthly,
        nextRunOn: _inDays(10),
      );
      final paused = await repository.addRule(
        amount: 700,
        type: TransactionType.expense,
        categoryId: rent.id,
        paidBy: Payer.shared,
        note: 'Gym',
        frequency: Frequency.monthly,
        nextRunOn: _inDays(1),
      );
      await repository.setRuleActive(paused.id, false);
    });

    await pumpMoney(tester);

    expect(find.text('2 active · Rent, in 3 days'), findsOneWidget);
    expect(find.text('−€500,00'), findsOneWidget);
    expect(find.text('Add rent, subscriptions…'), findsNothing);

    await disposeTree(tester);
  });
}
