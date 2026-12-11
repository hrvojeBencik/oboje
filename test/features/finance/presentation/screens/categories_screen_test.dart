import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart'
    show CategoryKind, Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/categories_screen.dart';
import 'package:oboje_app/features/finance/presentation/widgets/finance_icon_picker.dart';
import 'package:oboje_app/shared/widgets/app_segmented_control.dart';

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

  // See `finance_screen_test.dart` for why the tree is disposed
  // explicitly (drift's own cleanup `Timer` on stream cancellation).
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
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

  testWidgets('lists categories grouped under Expense/Income', (tester) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      await repository.addCategory(
        name: 'Groceries',
        icon: 'piggy-bank',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      await repository.addCategory(
        name: 'Salary',
        icon: 'piggy-bank',
        color: '#4A6B5D',
        kind: CategoryKind.income,
      );
    });

    await pumpCategories(tester);

    // Section headers use the overline style, upper-cased.
    expect(find.text('EXPENSE'), findsOneWidget);
    expect(find.text('INCOME'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    'hides the system "Settle up" category from the management list',
    (tester) async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      await tester.runAsync(() async {
        await repository.addCategory(
          name: 'Groceries',
          icon: 'piggy-bank',
          color: '#FF8A65',
          kind: CategoryKind.expense,
        );
        await repository.addCategory(
          name: 'Settle up',
          icon: 'wallet',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
      });

      await pumpCategories(tester);

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Settle up'), findsNothing);

      await disposeTree(tester);
    },
  );

  testWidgets('tapping "+" opens the add-category form with a name field, kind '
      'segment, icon picker and Save action (not a blank scrim)', (
    tester,
  ) async {
    await pumpCategories(tester);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(AppSegmentedControl), findsOneWidget);
    expect(find.byType(FinanceIconPicker), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('renaming a category persists the new name', (tester) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      await repository.addCategory(
        name: 'Groceries',
        icon: 'piggy-bank',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
    });

    await pumpCategories(tester);

    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('categoryActionRename')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Food');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Groceries'), findsNothing);

    List<Category> categories = const <Category>[];
    await tester.runAsync(() async {
      categories = await repository.watchCategories().first;
    });
    expect(categories.single.name, 'Food');

    await disposeTree(tester);
  });

  testWidgets('swipe-deleting a category still in use shows the categoryInUse '
      'SnackBar and keeps the category', (tester) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category category = await repository.addCategory(
        name: 'Groceries',
        icon: 'piggy-bank',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      await repository.addTransaction(
        amount: 1000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpCategories(tester);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(
      find.text("This category is used by a transaction and can't be deleted."),
      findsOneWidget,
    );
    expect(find.text('Groceries'), findsOneWidget);

    List<Category> categories = const <Category>[];
    await tester.runAsync(() async {
      categories = await repository.watchCategories().first;
    });
    expect(categories, hasLength(1));

    await disposeTree(tester);
  });

  testWidgets(
    'swipe-deleting an unused category removes it with an Undo SnackBar, '
    'and Undo restores it',
    (tester) async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      await tester.runAsync(() async {
        await repository.addCategory(
          name: 'Transport',
          icon: 'car',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
      });

      await pumpCategories(tester);
      expect(find.text('Transport'), findsOneWidget);

      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Transport'), findsNothing);
      expect(find.text('Category deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      List<Category> categories = const <Category>[];
      await tester.runAsync(() async {
        categories = await repository.watchCategories().first;
      });
      expect(
        categories,
        isEmpty,
        reason:
            'unlike RecurringCubit, the delete already committed by the '
            'time the row disappears — there is no separate pending-'
            'delete step to flush',
      );

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();

      expect(find.text('Transport'), findsOneWidget);
      await tester.runAsync(() async {
        categories = await repository.watchCategories().first;
      });
      expect(categories, hasLength(1));
      expect(categories.single.name, 'Transport');

      await disposeTree(tester);
    },
  );
}
