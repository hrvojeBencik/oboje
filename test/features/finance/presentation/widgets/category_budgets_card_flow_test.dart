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
import 'package:oboje_app/features/finance/presentation/screens/categories_screen.dart';
import 'package:oboje_app/features/plus/presentation/widgets/plus_paywall_sheet.dart';
import 'package:oboje_app/shared/widgets/app_progress_bar.dart';

import '../../../../support/plus_test_support.dart';

class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: FinanceRoute.page, initial: true),
    AutoRoute(page: CategoriesRoute.page),
  ];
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

  Future<void> seed(
    WidgetTester tester,
    Map<String, ({int budget, int spent})> categories,
  ) async {
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      for (final MapEntry<String, ({int budget, int spent})> e
          in categories.entries) {
        final Category c = await repo.addCategory(
          name: e.key,
          icon: 'cart',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
        if (e.value.budget > 0) {
          await repo.setCategoryBudget(c.id, e.value.budget);
        }
        if (e.value.spent > 0) {
          await repo.addTransaction(
            amount: e.value.spent,
            type: TransactionType.expense,
            categoryId: c.id,
            paidBy: Payer.user1,
            occurredOn: DateTime.now(),
          );
        }
      }
    });
  }

  Future<void> pumpMoney(WidgetTester tester, _TestRouter router) async {
    tester.view.physicalSize = const Size(393, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the three categories closest to their limit, in order, '
      'and not the fourth', (tester) async {
    usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Books': (budget: 10000, spent: 1000),
      'Dining': (budget: 10000, spent: 12000),
      'Groceries': (budget: 20000, spent: 17000),
      'Transport': (budget: 10000, spent: 3000),
      'Unbudgeted': (budget: 0, spent: 9000),
    });
    await pumpMoney(tester, _TestRouter());

    expect(find.byKey(const Key('categoryBudgetsCard')), findsOneWidget);
    final Finder card = find.byKey(const Key('categoryBudgetsCard'));
    for (final String name in <String>['Dining', 'Groceries', 'Transport']) {
      expect(
        find.descendant(of: card, matching: find.text(name)),
        findsOneWidget,
        reason: name,
      );
    }
    expect(
      find.descendant(of: card, matching: find.text('Books')),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.text('Unbudgeted')),
      findsNothing,
    );
    expect(
      find.descendant(of: card, matching: find.byType(AppProgressBar)),
      findsNWidgets(3),
    );

    // Closest to the limit first.
    Finder inCard(String name) =>
        find.descendant(of: card, matching: find.text(name));
    final double dining = tester.getTopLeft(inCard('Dining')).dy;
    final double groceries = tester.getTopLeft(inCard('Groceries')).dy;
    final double transport = tester.getTopLeft(inCard('Transport')).dy;
    expect(dining, lessThan(groceries));
    expect(groceries, lessThan(transport));
    expect(find.text('€20,00 over'), findsOneWidget);
    expect(find.text('€30,00 left'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('is hidden when no category has a budget', (tester) async {
    usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 0, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());
    expect(find.byKey(const Key('categoryBudgetsCard')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('is hidden without Plus even when budgets exist', (tester) async {
    usePlus(plus: false);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 10000, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());
    expect(find.byKey(const Key('categoryBudgetsCard')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('disappears when the last budget is removed', (tester) async {
    usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 10000, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());
    expect(find.byKey(const Key('categoryBudgetsCard')), findsOneWidget);

    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      final List<Category> cats = await repo.watchCategories().first;
      await repo.setCategoryBudget(cats.single.id, null);
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('categoryBudgetsCard')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('tapping a row opens that category budget sheet', (tester) async {
    usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 10000, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('categoryBudgetsCard')),
        matching: find.text('Groceries'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Budget for Groceries'), findsOneWidget);
    expect(find.byKey(const Key('categoryBudgetRemoveButton')), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('a tap after Plus lapsed opens the paywall, not the budget '
      'sheet', (tester) async {
    final access = usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 10000, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());

    // Plus ends; the card has not rebuilt yet when the row is tapped.
    access.debugGrant = false;
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('categoryBudgetsCard')),
        matching: find.text('Groceries'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Budget for Groceries'), findsNothing);
    expect(find.byKey(const Key('categoryBudgetRemoveButton')), findsNothing);
    expect(find.byType(PlusPaywallSheet), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('See all opens the Categories screen', (tester) async {
    usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 10000, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());

    await tester.tap(find.byKey(const Key('categoryBudgetsSeeAll')));
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesScreen), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('the monthly limit sheet links to the Categories screen', (
    tester,
  ) async {
    usePlus(plus: true);
    await seed(tester, <String, ({int budget, int spent})>{
      'Groceries': (budget: 10000, spent: 5000),
    });
    await pumpMoney(tester, _TestRouter());

    await tester.tap(find.byKey(const Key('monthlyBudgetEmptyCard')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('monthlyBudgetCategoryLink')), findsOneWidget);

    await tester.tap(find.byKey(const Key('monthlyBudgetCategoryLink')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('monthlyBudgetCategoryLink')), findsNothing);
    expect(find.byType(CategoriesScreen), findsOneWidget);
    await disposeTree(tester);
  });
}
