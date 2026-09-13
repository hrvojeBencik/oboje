import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/screens/recurring_screen.dart';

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

  Future<void> pumpRecurring(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RecurringScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty state offers New recurring', (tester) async {
    await pumpRecurring(tester);

    expect(find.text('No recurring rules yet'), findsOneWidget);
    expect(find.text('New recurring'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    'rule row renders its frequency/next-run caption and toggling the '
    'switch calls through to setRuleActive',
    (tester) async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      await tester.runAsync(() async {
        final Category category = await repository.addCategory(
          name: 'Rent',
          icon: 'home',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
        await repository.addRule(
          amount: 50000,
          type: TransactionType.expense,
          categoryId: category.id,
          paidBy: Payer.user1,
          frequency: Frequency.monthly,
          nextRunOn: DateTime(2026, 10, 1),
        );
      });

      await pumpRecurring(tester);

      expect(find.text('Rent'), findsOneWidget);
      expect(find.textContaining('Monthly'), findsOneWidget);
      expect(find.textContaining('next 1 Oct'), findsOneWidget);

      final Switch switchWidget = tester.widget<Switch>(find.byType(Switch));
      expect(switchWidget.value, isTrue);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      List<RecurringRule> rules = const <RecurringRule>[];
      await tester.runAsync(() async {
        rules = await repository.watchRules().first;
      });
      expect(rules.single.isActive, isFalse);

      await disposeTree(tester);
    },
  );

  testWidgets('swipe-delete a rule shows undo, and Undo restores it', (
    tester,
  ) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category category = await repository.addCategory(
        name: 'Rent',
        icon: 'home',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repository.addRule(
        amount: 50000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        frequency: Frequency.monthly,
        nextRunOn: DateTime(2026, 10, 1),
      );
    });

    await pumpRecurring(tester);
    expect(find.text('Rent'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Rule deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Rule deleted'), findsNothing);

    await disposeTree(tester);
  });
}
