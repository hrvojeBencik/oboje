import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/monthly_budget.dart';

Category _cat(String id, {String name = 'Groceries', String icon = 'cart'}) =>
    Category(
      id: id,
      name: name,
      icon: icon,
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );

Transaction _t(
  String id,
  int amount, {
  TransactionType type = TransactionType.expense,
  String? categoryId = 'c1',
  Payer paidBy = Payer.user1,
  DateTime? on,
}) => Transaction(
  id: id,
  amount: amount,
  type: type,
  categoryId: categoryId,
  paidBy: paidBy,
  occurredOn: on ?? DateTime(2026, 3, 10),
  createdBy: 'u1',
  updatedAt: DateTime(2026, 3, 10),
);

void main() {
  final Category groceries = _cat('c1');
  final Category systemSettleUp = _cat(
    'sys',
    name: 'Settle up',
    icon: 'wallet',
  );
  final List<Category> categories = <Category>[groceries, systemSettleUp];

  group('computeMonthlyBudget', () {
    test('returns null when limit is null or non-positive', () {
      expect(
        computeMonthlyBudget(
          limit: null,
          transactions: [_t('e1', 5000)],
          categories: categories,
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
      expect(
        computeMonthlyBudget(
          limit: 0,
          transactions: [_t('e1', 5000)],
          categories: categories,
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
    });

    test('counts only expenses and excludes income, funds, settlements '
        'and system categories (matching computeSpendingOverview)', () {
      final MonthlyBudget budget = computeMonthlyBudget(
        limit: 100000,
        transactions: [
          _t('e1', 25000),
          _t('inc', 500000, type: TransactionType.income),
          _t('dep', 30000, type: TransactionType.fundDeposit, categoryId: null),
          _t(
            'wd',
            10000,
            type: TransactionType.fundWithdrawal,
            categoryId: null,
          ),
          _t('settle', 40000, type: TransactionType.settlement),
          _t('sys-exp', 15000, categoryId: 'sys'),
        ],
        categories: categories,
        today: DateTime(2026, 3, 15),
      )!;
      expect(budget.spent, 25000);
      expect(budget.remaining, 75000);
      expect(budget.isOver, isFalse);
      expect(budget.overBy, 0);
      expect(budget.tone, MonthlyBudgetTone.normal);
      expect(budget.fraction, closeTo(0.25, 1e-9));
    });

    test('respects half-open calendar month boundaries and rolls over on '
        'the 1st', () {
      final List<Transaction> txns = [
        _t('feb-end', 9900, on: DateTime(2026, 2, 28, 23, 59)),
        _t('mar-start', 1000, on: DateTime(2026, 3, 1, 0, 0)),
        _t('mar-end', 2000, on: DateTime(2026, 3, 31, 23, 59)),
        _t('apr-start', 4000, on: DateTime(2026, 4, 1, 0, 0)),
      ];

      final MonthlyBudget march = computeMonthlyBudget(
        limit: 10000,
        transactions: txns,
        categories: categories,
        today: DateTime(2026, 3, 20),
      )!;
      expect(march.month, DateTime(2026, 3, 1));
      expect(march.spent, 3000);
      expect(march.daysLeft, 12); // March 20..31 inclusive

      // Automatic rollover on April 1: March expenses no longer count.
      final MonthlyBudget april = computeMonthlyBudget(
        limit: 10000,
        transactions: txns,
        categories: categories,
        today: DateTime(2026, 4, 1),
      )!;
      expect(april.month, DateTime(2026, 4, 1));
      expect(april.spent, 4000);
      expect(april.daysLeft, 30);
    });

    test('daysLeft handles leap February, non-leap February and last day', () {
      final MonthlyBudget leapFeb = computeMonthlyBudget(
        limit: 10000,
        transactions: const [],
        categories: categories,
        today: DateTime(2028, 2, 1),
      )!;
      expect(leapFeb.daysLeft, 29);

      final MonthlyBudget nonLeapFeb = computeMonthlyBudget(
        limit: 10000,
        transactions: const [],
        categories: categories,
        today: DateTime(2026, 2, 1),
      )!;
      expect(nonLeapFeb.daysLeft, 28);

      final MonthlyBudget lastDay = computeMonthlyBudget(
        limit: 10000,
        transactions: [_t('e1', 4000, on: DateTime(2026, 3, 31))],
        categories: categories,
        today: DateTime(2026, 3, 31),
      )!;
      expect(lastDay.daysLeft, 1);
      expect(lastDay.dailyAllowance, 6000);
    });

    test(
      'warning starts at exactly 80% and over starts strictly above 100%',
      () {
        MonthlyBudget at(int spent) => computeMonthlyBudget(
          limit: 10000,
          transactions: [_t('e1', spent)],
          categories: categories,
          today: DateTime(2026, 3, 10),
        )!;

        expect(at(7999).tone, MonthlyBudgetTone.normal);
        expect(at(8000).tone, MonthlyBudgetTone.warning);
        expect(at(8000).isWarning, isTrue);
        expect(at(8000).isOver, isFalse);

        expect(at(10000).tone, MonthlyBudgetTone.warning);
        expect(at(10000).remaining, 0);
        expect(at(10000).dailyAllowance, isNull);

        final MonthlyBudget over = at(10001);
        expect(over.tone, MonthlyBudgetTone.over);
        expect(over.isOver, isTrue);
        expect(over.overBy, 1);
        expect(over.remaining, -1);
        expect(over.fraction, 1.0);
        expect(over.dailyAllowance, isNull);
      },
    );

    test('dailyAllowance divides remaining evenly with floor rounding', () {
      // March 29..31 = 3 days left, remaining = 10000 -> 3333 per day.
      final MonthlyBudget budget = computeMonthlyBudget(
        limit: 10000,
        transactions: const [],
        categories: categories,
        today: DateTime(2026, 3, 29),
      )!;
      expect(budget.daysLeft, 3);
      expect(budget.dailyAllowance, 3333);
    });
  });

  group('computeMonthlyBaseSpent & computeMonthlyBudgetPreview', () {
    test('excludingTransactionId prevents double counting when editing', () {
      final List<Transaction> txns = [
        _t('t1', 5000, on: DateTime(2026, 3, 5)),
        _t('t2', 3000, on: DateTime(2026, 3, 10)),
      ];
      final int baseForNew = computeMonthlyBaseSpent(
        transactions: txns,
        categories: categories,
        today: DateTime(2026, 3, 15),
      );
      expect(baseForNew, 8000);

      final int baseEditingT1 = computeMonthlyBaseSpent(
        transactions: txns,
        categories: categories,
        today: DateTime(2026, 3, 15),
        excludingTransactionId: 't1',
      );
      expect(baseEditingT1, 3000);

      // Typing €70 while editing t1 (was €50) projects 30 + 70 = €100, not €150.
      final MonthlyBudgetPreview preview = computeMonthlyBudgetPreview(
        limit: 12000,
        baseSpent: baseEditingT1,
        typedAmount: 7000,
        isExpense: true,
        date: DateTime(2026, 3, 5),
        today: DateTime(2026, 3, 15),
      )!;
      expect(preview.projectedSpent, 10000);
      expect(preview.remaining, 2000);
      expect(preview.tone, MonthlyBudgetTone.warning); // 10000/12000 = 83.3%
      expect(preview.hasTypedAmount, isTrue);
    });

    test(
      'transitions from left this month -> left after this -> over limit',
      () {
        // Initial empty input
        final MonthlyBudgetPreview initial = computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 6000,
          typedAmount: null,
          isExpense: true,
          date: DateTime(2026, 3, 15),
          today: DateTime(2026, 3, 15),
        )!;
        expect(initial.hasTypedAmount, isFalse);
        expect(initial.remaining, 4000);
        expect(initial.tone, MonthlyBudgetTone.normal);

        // Typing €25 pushes spent to €85 (85% -> warning)
        final MonthlyBudgetPreview warn = computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 6000,
          typedAmount: 2500,
          isExpense: true,
          date: DateTime(2026, 3, 15),
          today: DateTime(2026, 3, 15),
        )!;
        expect(warn.hasTypedAmount, isTrue);
        expect(warn.remaining, 1500);
        expect(warn.tone, MonthlyBudgetTone.warning);

        // Typing €50 pushes spent to €110 (€10 over)
        final MonthlyBudgetPreview over = computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 6000,
          typedAmount: 5000,
          isExpense: true,
          date: DateTime(2026, 3, 15),
          today: DateTime(2026, 3, 15),
        )!;
        expect(over.isOver, isTrue);
        expect(over.overBy, 1000);
        expect(over.tone, MonthlyBudgetTone.over);
      },
    );

    test('returns null when limit unset, not an expense, excluded category, '
        'or date is in another month/year', () {
      expect(
        computeMonthlyBudgetPreview(
          limit: null,
          baseSpent: 0,
          typedAmount: 500,
          isExpense: true,
          date: DateTime(2026, 3, 15),
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
      expect(
        computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 0,
          typedAmount: 500,
          isExpense: false,
          date: DateTime(2026, 3, 15),
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
      expect(
        computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 0,
          typedAmount: 500,
          isExpense: true,
          isExcludedCategory: true,
          date: DateTime(2026, 3, 15),
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
      // Previous month
      expect(
        computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 0,
          typedAmount: 500,
          isExpense: true,
          date: DateTime(2026, 2, 28),
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
      // Next month
      expect(
        computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 0,
          typedAmount: 500,
          isExpense: true,
          date: DateTime(2026, 4, 1),
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
      // Same month, different year
      expect(
        computeMonthlyBudgetPreview(
          limit: 10000,
          baseSpent: 0,
          typedAmount: 500,
          isExpense: true,
          date: DateTime(2025, 3, 15),
          today: DateTime(2026, 3, 15),
        ),
        isNull,
      );
    });
  });
}
