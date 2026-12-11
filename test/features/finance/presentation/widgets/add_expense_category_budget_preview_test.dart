import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/widgets/add_transaction_sheet.dart';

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

  testWidgets('add-expense preview shows category budget when budgeted, and '
      'falls back to monthly limit for unbudgeted categories', (tester) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    usePlus(plus: true);

    // Couple monthly limit €500; Groceries has €200 budget with €80 spent.
    getIt<CurrentPartnership>().updateMonthlyBudgetCents(50000);
    final FinanceRepository repo = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category groceries = await repo.addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repo.setCategoryBudget(groceries.id, 20000);
      await repo.addCategory(
        name: 'Transport',
        icon: 'car',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repo.addTransaction(
        amount: 8000,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showAddTransactionSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Groceries is auto-selected (most recently used): shows category budget.
    expect(find.text('Groceries: €120,00 left this month'), findsOneWidget);

    // Type €50 -> €70 left after this.
    await tester.tap(find.text('5'));
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    expect(find.text('Groceries: €70,00 left after this'), findsOneWidget);

    // Type 0 -> €500 -> €380 over!
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    expect(find.text('Groceries: €380,00 over'), findsOneWidget);

    // Switch category to Transport (unbudgeted) -> falls back to couple limit
    // (€500 limit, €80 base spent + €500 typed = €580 -> €80 over the limit).
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    expect(find.text('€80,00 over the limit'), findsOneWidget);
    expect(find.textContaining('Groceries:'), findsNothing);

    await tester.tap(find.byKey(const Key('closeTransactionButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    await disposeTree(tester);
  });
}
