import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_color_tokens.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/categories_screen.dart';

import '../../../../support/plus_test_support.dart';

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

  Future<Category> addCategory(
    WidgetTester tester,
    String name, {
    CategoryKind kind = CategoryKind.expense,
    int? budget,
    int spent = 0,
  }) async {
    late Category category;
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      category = await repo.addCategory(
        name: name,
        icon: 'cart',
        color: '#4A6B5D',
        kind: kind,
      );
      if (budget != null) await repo.setCategoryBudget(category.id, budget);
      if (spent > 0) {
        await repo.addTransaction(
          amount: spent,
          type: TransactionType.expense,
          categoryId: category.id,
          paidBy: Payer.user1,
          occurredOn: DateTime.now(),
        );
      }
    });
    return category;
  }

  Future<void> openActions(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  group('the action sheet', () {
    testWidgets(
      'an expense category offers Rename, Set monthly budget and Delete',
      (tester) async {
        usePhoneSurface(tester);
        usePlus(plus: true);
        await addCategory(tester, 'Groceries');
        await pumpCategories(tester);
        await openActions(tester, 'Groceries');

        expect(find.byKey(const Key('categoryActionRename')), findsOneWidget);
        expect(find.byKey(const Key('categoryActionBudget')), findsOneWidget);
        expect(find.byKey(const Key('categoryActionDelete')), findsOneWidget);
        expect(find.text('Rename'), findsOneWidget);
        expect(find.text('Set monthly budget'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);
        await disposeTree(tester);
      },
    );

    testWidgets('the budget row says Edit monthly budget once there is one', (
      tester,
    ) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Groceries', budget: 20000);
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');

      expect(find.text('Edit monthly budget'), findsOneWidget);
      expect(find.text('Set monthly budget'), findsNothing);
      await disposeTree(tester);
    });

    testWidgets('an income category has no budget row', (tester) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Salary', kind: CategoryKind.income);
      await pumpCategories(tester);
      await openActions(tester, 'Salary');

      expect(find.byKey(const Key('categoryActionRename')), findsOneWidget);
      expect(find.byKey(const Key('categoryActionDelete')), findsOneWidget);
      expect(find.byKey(const Key('categoryActionBudget')), findsNothing);
      await disposeTree(tester);
    });

    testWidgets('Rename opens the rename dialog with the current name', (
      tester,
    ) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Groceries');
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');
      await tester.tap(find.byKey(const Key('categoryActionRename')));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Groceries'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsOneWidget);
      await disposeTree(tester);
    });

    testWidgets('Delete removes an unused category and offers Undo', (
      tester,
    ) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Groceries');
      await addCategory(tester, 'Dining');
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');
      await tester.tap(find.byKey(const Key('categoryActionDelete')));
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsNothing);
      expect(find.text('Dining'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsOneWidget);
      await disposeTree(tester);
    });

    testWidgets('Delete on a category in use keeps it and says so', (
      tester,
    ) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Groceries', spent: 1000);
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');
      await tester.tap(find.byKey(const Key('categoryActionDelete')));
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsOneWidget);
      expect(
        find.text(
          AppLocalizations.of(tester.element(find.text('Groceries')))
              .categoryInUse,
        ),
        findsOneWidget,
      );
      await disposeTree(tester);
    });
  });

  group('Set monthly budget', () {
    testWidgets('without Plus it opens the paywall and never the budget '
        'sheet', (tester) async {
      usePhoneSurface(tester);
      usePlus(plus: false);
      await addCategory(tester, 'Groceries');
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');
      await tester.tap(find.byKey(const Key('categoryActionBudget')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
      expect(find.byKey(const Key('categoryBudgetSaveButton')), findsNothing);
      await tester.tap(find.byKey(const Key('plusCloseButton')));
      await tester.pumpAndSettle();
      await disposeTree(tester);
    });

    testWidgets('with Plus it opens the sheet titled with the category and '
        'the current amount', (tester) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Groceries', budget: 12050);
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');
      await tester.tap(find.byKey(const Key('categoryActionBudget')));
      await tester.pumpAndSettle();

      expect(find.text('Budget for Groceries'), findsOneWidget);
      expect(find.byKey(const Key('categoryBudgetSaveButton')), findsOneWidget);
      expect(
        find.byKey(const Key('categoryBudgetRemoveButton')),
        findsOneWidget,
      );
      expect(find.textContaining('120,50'), findsOneWidget);
      await disposeTree(tester);
    });

    testWidgets('saving syncs only the monthly budget column', (tester) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      await addCategory(tester, 'Groceries');
      final AppDatabase db = getIt<AppDatabase>();
      await tester.runAsync(() async {
        for (final OutboxRow row in await db.outboxDao.pending()) {
          await db.outboxDao.markDone(row.seq);
        }
      });
      await pumpCategories(tester);
      await openActions(tester, 'Groceries');
      await tester.tap(find.byKey(const Key('categoryActionBudget')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3'));
      await tester.tap(find.text('0'));
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('categoryBudgetSaveButton')));
      await tester.pumpAndSettle();

      late List<OutboxRow> pending;
      await tester.runAsync(() async => pending = await db.outboxDao.pending());
      expect(pending, hasLength(1));
      final Map<String, dynamic> patch =
          jsonDecode(pending.single.payload) as Map<String, dynamic>;
      expect(patch.keys.toSet(), <String>{
        'id',
        'updated_at',
        'monthly_budget_minor',
      });
      expect(patch['monthly_budget_minor'], 30000);
      await disposeTree(tester);
    });
  });

  group('progress bar on the row', () {
    testWidgets('colour is accent below 80, warning from 80, negative at '
        '100', (tester) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      final Category low = await addCategory(
        tester,
        'Low',
        budget: 10000,
        spent: 7900,
      );
      final Category at80 = await addCategory(
        tester,
        'At80',
        budget: 10000,
        spent: 8000,
      );
      final Category at99 = await addCategory(
        tester,
        'At99',
        budget: 10000,
        spent: 9900,
      );
      final Category at100 = await addCategory(
        tester,
        'At100',
        budget: 10000,
        spent: 10000,
      );
      final Category over = await addCategory(
        tester,
        'Over',
        budget: 10000,
        spent: 15000,
      );
      await pumpCategories(tester);

      Color barColor(Category c) {
        final Finder box = find.descendant(
          of: find.byKey(Key('categoryRowBudget:${c.id}')),
          matching: find.byType(ColoredBox),
        );
        // First ColoredBox is the track, the last one is the fill.
        return tester.widget<ColoredBox>(box.last).color;
      }

      const AppColorTokens c = AppColorTokens.light;
      expect(barColor(low), c.accent);
      expect(barColor(at80), c.warning);
      expect(barColor(at99), c.warning);
      expect(barColor(at100), c.negative);
      expect(barColor(over), c.negative);

      expect(find.text('€79,00 of €100,00'), findsOneWidget);
      expect(find.text('€150,00 of €100,00'), findsOneWidget);
      await disposeTree(tester);
    });

    testWidgets('a category without a budget shows no bar, and neither does '
        'income', (tester) async {
      usePhoneSurface(tester);
      usePlus(plus: true);
      final Category plain = await addCategory(tester, 'Plain');
      final Category salary = await addCategory(
        tester,
        'Salary',
        kind: CategoryKind.income,
      );
      await pumpCategories(tester);
      expect(find.byKey(Key('categoryRowBudget:${plain.id}')), findsNothing);
      expect(find.byKey(Key('categoryRowBudget:${salary.id}')), findsNothing);
      await disposeTree(tester);
    });

    testWidgets('without Plus the budget bar is hidden, and it appears when '
        'Plus starts', (tester) async {
      usePhoneSurface(tester);
      final access = usePlus(plus: false);
      final Category c = await addCategory(
        tester,
        'Groceries',
        budget: 10000,
        spent: 5000,
      );
      await pumpCategories(tester);
      expect(find.byKey(Key('categoryRowBudget:${c.id}')), findsNothing);

      access.debugGrant = true;
      await tester.pumpAndSettle();
      expect(find.byKey(Key('categoryRowBudget:${c.id}')), findsOneWidget);
      await disposeTree(tester);
    });
  });
}
