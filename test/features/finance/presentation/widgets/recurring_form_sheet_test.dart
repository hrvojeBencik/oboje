import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/widgets/recurring_form_sheet.dart';
import 'package:oboje_app/shared/widgets/app_amount_numpad.dart';
import 'package:oboje_app/shared/widgets/app_button.dart';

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

  Future<Category> seedRent(WidgetTester tester) async {
    late Category category;
    await tester.runAsync(() async {
      category = await getIt<FinanceRepository>().addCategory(
        name: 'Rent',
        icon: 'home',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
    });
    return category;
  }

  Future<List<RecurringRule>> savedRules(WidgetTester tester) async {
    List<RecurringRule> rules = const <RecurringRule>[];
    await tester.runAsync(() async {
      rules = await getIt<FinanceRepository>().watchRules().first;
    });
    return rules;
  }

  Future<void> openForm(
    WidgetTester tester,
    Category category, {
    RecurringRule? rule,
  }) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showRecurringFormSheet(
                  context,
                  categories: [category],
                  funds: const [],
                  rule: rule,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    final Finder saveButton = find.widgetWithText(AppButton, 'Save');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
  }

  testWidgets('has no payer choice, and a new rule is saved shared', (
    tester,
  ) async {
    final Category rent = await seedRent(tester);
    await openForm(tester, rent);

    expect(find.text('You'), findsNothing);
    expect(find.text('Former partner'), findsNothing);
    expect(find.text('Shared'), findsNothing);
    expect(find.text('Weekly'), findsOneWidget);

    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AppAmountNumpad),
        matching: find.text('5'),
      ),
    );
    await tester.pumpAndSettle();
    await save(tester);

    final List<RecurringRule> rules = await savedRules(tester);
    expect(rules, hasLength(1));
    expect(rules.single.amount, 500);
    expect(rules.single.paidBy, Payer.shared);

    await disposeTree(tester);
  });

  testWidgets('editing a rule that someone paid for saves it shared', (
    tester,
  ) async {
    final Category rent = await seedRent(tester);
    late RecurringRule existing;
    await tester.runAsync(() async {
      existing = await getIt<FinanceRepository>().addRule(
        amount: 50000,
        type: TransactionType.expense,
        categoryId: rent.id,
        paidBy: Payer.user1,
        frequency: Frequency.monthly,
        nextRunOn: DateTime.now().add(const Duration(days: 20)),
      );
    });
    await openForm(tester, rent, rule: existing);

    await save(tester);

    final List<RecurringRule> rules = await savedRules(tester);
    expect(rules.single.paidBy, Payer.shared);
    expect(rules.single.amount, 50000);

    await disposeTree(tester);
  });
}
