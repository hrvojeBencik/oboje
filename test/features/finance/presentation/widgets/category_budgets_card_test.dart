import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_color_tokens.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/category_budget.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/finance_screen.dart';
import 'package:oboje_app/features/finance/presentation/widgets/category_budgets_card.dart';
import 'package:oboje_app/features/finance/presentation/widgets/monthly_budget_sheet.dart';
import 'package:oboje_app/shared/widgets/app_progress_bar.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) => MaterialApp(
    theme: theme ?? AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );

  Category cat(String id, String name, int budget) => Category(
    id: id,
    name: name,
    icon: 'cart',
    color: '#4A6B5D',
    kind: CategoryKind.expense,
    monthlyBudgetMinor: budget,
  );

  testWidgets('CategoryBudgetsCardView shows top 3 closest to limit with '
      'semantic bar colors and handles See all', (tester) async {
    bool seeAllTapped = false;
    CategoryBudgetProgress? tappedItem;
    final List<CategoryBudgetProgress> items = <CategoryBudgetProgress>[
      CategoryBudgetProgress(
        category: cat('c1', 'Dining', 10000),
        limit: 10000,
        spent: 12000, // 120% -> over
      ),
      CategoryBudgetProgress(
        category: cat('c2', 'Groceries', 20000),
        limit: 20000,
        spent: 17000, // 85% -> warning
      ),
      CategoryBudgetProgress(
        category: cat('c3', 'Transport', 10000),
        limit: 10000,
        spent: 3000, // 30% -> normal
      ),
      CategoryBudgetProgress(
        category: cat('c4', 'Books', 10000),
        limit: 10000,
        spent: 1000, // 4th item: not shown
      ),
    ];

    await tester.pumpWidget(
      wrap(
        CategoryBudgetsCardView(
          items: items,
          currency: 'EUR',
          onSeeAll: () => seeAllTapped = true,
          onTapItem: (CategoryBudgetProgress p) => tappedItem = p,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('categoryBudgetsCard')), findsOneWidget);
    expect(find.text('Dining'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('Books'), findsNothing);

    final List<AppProgressBar> bars = tester
        .widgetList<AppProgressBar>(find.byType(AppProgressBar))
        .toList();
    expect(bars, hasLength(3));
    expect(bars[0].color, AppColorTokens.light.negative);
    expect(bars[1].color, AppColorTokens.light.warning);
    expect(bars[2].color, AppColorTokens.light.accent);

    await tester.tap(find.byKey(const Key('categoryBudgetsSeeAll')));
    await tester.pumpAndSettle();
    expect(seeAllTapped, isTrue);

    await tester.tap(find.byKey(const Key('categoryBudgetRow:c2')));
    await tester.pumpAndSettle();
    expect(tappedItem?.category.id, 'c2');
  });

  group('Money tab integration & MonthlyBudgetSheet link', () {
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

    testWidgets('CategoryBudgetsCard shows on Money tab with Plus and hides '
        'when Plus is off', (tester) async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      await tester.runAsync(() async {
        final Category c = await repo.addCategory(
          name: 'Groceries',
          icon: 'cart',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
        await repo.setCategoryBudget(c.id, 30000);
        await repo.addTransaction(
          amount: 15000,
          type: TransactionType.expense,
          categoryId: c.id,
          paidBy: Payer.user1,
          occurredOn: DateTime.now(),
        );
      });

      final plus = usePlus(plus: false);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FinanceScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('categoryBudgetsCard')), findsNothing);

      // Grant Plus: card appears live!
      plus.debugGrant = true;
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('categoryBudgetsCard')), findsOneWidget);
      expect(find.text('€150,00 left'), findsOneWidget);

      await disposeTree(tester);
    });

    testWidgets('MonthlyBudgetSheet includes a link to Category budgets', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showMonthlyBudgetSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('monthlyBudgetCategoryLink')),
        findsOneWidget,
      );
      expect(find.text('Category budgets'), findsOneWidget);

      await disposeTree(tester);
    });
  });

  testWidgets('the header does not overflow with a long title at 2x text on a '
      'narrow screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: CategoryBudgetsCardView(
            items: <CategoryBudgetProgress>[
              CategoryBudgetProgress(
                category: cat('c1', 'Dining', 10000),
                limit: 10000,
                spent: 5000,
              ),
            ],
            currency: 'EUR',
            onSeeAll: () {},
            onTapItem: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
