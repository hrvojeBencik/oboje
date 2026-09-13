import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart'
    show CategoryKind, Payer, TransactionType;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/screens/categories_screen.dart';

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

    expect(find.text('Expense'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);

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
}
