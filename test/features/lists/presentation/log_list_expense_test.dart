import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart'
    show CategoryKind, ListType;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/bloc/list_detail_cubit.dart';
import 'package:twogether_app/features/lists/presentation/screens/list_detail_screen.dart';
import 'package:twogether_app/features/lists/presentation/screens/shopping_mode_screen.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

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
    ListDetailCubit.undoDelay = const Duration(seconds: 8);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  /// A "Groceries" list: Bread (2,50, ticked), Milk (ticked, no price),
  /// plus optional unticked Eggs (3,00).
  Future<ShoppingList> pump(
    WidgetTester tester,
    Widget Function(String listId) home, {
    bool withUnticked = false,
    bool tickAll = true,
  }) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late ShoppingList list;
    await tester.runAsync(() async {
      final ListsRepository repo = getIt<ListsRepository>();
      list = await repo.createList(name: 'Groceries', type: ListType.complex);
      final ListItem bread = await repo.addItem(list.id, 'Bread');
      final ListItem milk = await repo.addItem(list.id, 'Milk');
      await repo.updateItem(bread.id, estimatedCost: 250);
      if (tickAll) {
        await repo.setChecked(bread.id, true);
        await repo.setChecked(milk.id, true);
      }
      if (withUnticked) {
        final ListItem eggs = await repo.addItem(list.id, 'Eggs');
        await repo.updateItem(eggs.id, estimatedCost: 300);
      }
      await getIt<FinanceRepository>().addCategory(
        name: 'Rent',
        icon: 'home',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      await getIt<FinanceRepository>().addCategory(
        name: 'Namirnice',
        icon: 'cart',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home(list.id),
      ),
    );
    await tester.pumpAndSettle();
    return list;
  }

  Finder inSheet(Finder f) =>
      find.descendant(of: find.byType(AddTransactionSheet), matching: f);

  void expectPrefilledSheet(WidgetTester tester) {
    expect(find.byType(AddTransactionSheet), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€2,50',
      ),
      findsOneWidget,
    );
    expect(inSheet(find.text('Groceries · 2 items')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('categoryChip')),
        matching: find.text('Namirnice'),
      ),
      findsOneWidget,
    );
  }

  Future<List<Transaction>> transactions(WidgetTester tester) async {
    List<Transaction> out = const <Transaction>[];
    await tester.runAsync(() async {
      out = await getIt<FinanceRepository>().watchTransactions().first;
    });
    return out;
  }

  Future<List<ListItem>> items(WidgetTester tester, String listId) async {
    List<ListItem> out = const <ListItem>[];
    await tester.runAsync(() async {
      out = await getIt<ListsRepository>().watchItems(listId).first;
    });
    return out;
  }

  testWidgets('shopping mode: "Log as expense" opens the prefilled sheet', (
    tester,
  ) async {
    await pump(tester, (String id) => ShoppingModeScreen(listId: id));

    expect(find.text('All done'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
    await tester.tap(find.byKey(const Key('shoppingLogExpenseButton')));
    await tester.pumpAndSettle();

    expectPrefilledSheet(tester);
    await disposeTree(tester);
  });

  testWidgets('shopping mode: no log button until everything is ticked', (
    tester,
  ) async {
    await pump(
      tester,
      (String id) => ShoppingModeScreen(listId: id),
      tickAll: false,
    );
    expect(find.byKey(const Key('shoppingLogExpenseButton')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('shopping mode: save offers Clear ticked items, Undo restores', (
    tester,
  ) async {
    final ShoppingList list = await pump(
      tester,
      (String id) => ShoppingModeScreen(listId: id),
    );
    await tester.tap(find.byKey(const Key('shoppingLogExpenseButton')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AddTransactionSheet),
        matching: find.widgetWithText(AppButton, 'Add expense'),
      ),
    );
    await tester.pumpAndSettle();

    final List<Transaction> saved = await transactions(tester);
    expect(saved, hasLength(1));
    expect(saved.single.amount, 250);
    expect(saved.single.note, 'Groceries · 2 items');

    expect(find.text('Expense logged'), findsOneWidget);
    // Nothing is deleted on its own.
    expect(await items(tester, list.id), hasLength(2));

    await tester.tap(find.text('Clear ticked items'));
    await tester.pumpAndSettle();
    expect(find.text('2 items removed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('All done'), findsOneWidget);
    expect(find.text('2 items removed'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('list detail: overflow action logs the trip, clear removes only '
      'ticked items', (tester) async {
    final ShoppingList list = await pump(
      tester,
      (String id) => ListDetailScreen(listId: id),
      withUnticked: true,
    );

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log as expense'));
    await tester.pumpAndSettle();
    expectPrefilledSheet(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(AddTransactionSheet),
        matching: find.widgetWithText(AppButton, 'Add expense'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Expense logged'), findsOneWidget);

    await tester.tap(find.text('Clear ticked items'));
    await tester.pumpAndSettle();
    expect(find.text('Eggs'), findsOneWidget);
    expect(find.text('2 items removed'), findsOneWidget);

    // Only the two ticked items are pending removal; the unticked one
    // stays in view (the repository-level delete is covered by the cubit
    // tests).
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('2 items removed'), findsNothing);
    expect(await items(tester, list.id), hasLength(3));
    await disposeTree(tester);
  });

  testWidgets('list detail: the action is disabled with nothing ticked', (
    tester,
  ) async {
    await pump(
      tester,
      (String id) => ListDetailScreen(listId: id),
      tickAll: false,
    );
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log as expense'));
    await tester.pumpAndSettle();
    expect(find.byType(AddTransactionSheet), findsNothing);
    await disposeTree(tester);
  });
}
