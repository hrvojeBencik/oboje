import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/finance/domain/category_budget.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/monthly_budget.dart';

Category cat(
  String id,
  String name, {
  int? budget,
  CategoryKind kind = CategoryKind.expense,
  String icon = 'cart',
}) => Category(
  id: id,
  name: name,
  icon: icon,
  color: '#4A6B5D',
  kind: kind,
  monthlyBudgetMinor: budget,
);

Transaction exp(
  String id,
  int amount,
  DateTime on, {
  String? categoryId = 'c1',
  TransactionType type = TransactionType.expense,
}) => Transaction(
  id: id,
  amount: amount,
  type: type,
  categoryId: categoryId,
  paidBy: Payer.user1,
  occurredOn: on,
  createdBy: 'u1',
  updatedAt: on,
);

CategoryBudgetProgress progress(int limit, int spent) => CategoryBudgetProgress(
  category: cat('c1', 'Groceries', budget: limit),
  limit: limit,
  spent: spent,
);

void main() {
  group('CategoryBudgetProgress', () {
    test('normal below 80 percent', () {
      final CategoryBudgetProgress p = progress(10000, 7999);
      expect(p.tone, MonthlyBudgetTone.normal);
      expect(p.isWarning, isFalse);
      expect(p.isAtOrOverLimit, isFalse);
      expect(p.remaining, 2001);
    });

    test('warning from exactly 80 percent up to just under 100', () {
      for (final int spent in <int>[8000, 9999]) {
        final CategoryBudgetProgress p = progress(10000, spent);
        expect(p.tone, MonthlyBudgetTone.warning, reason: '$spent');
        expect(p.isWarning, isTrue);
        expect(p.isOver, isFalse);
      }
    });

    test('over from exactly 100 percent, "over by" only once past it', () {
      final CategoryBudgetProgress atLimit = progress(10000, 10000);
      expect(atLimit.tone, MonthlyBudgetTone.over);
      expect(atLimit.isAtOrOverLimit, isTrue);
      expect(atLimit.isOver, isFalse);
      expect(atLimit.overBy, 0);
      expect(atLimit.remaining, 0);
      expect(atLimit.isWarning, isFalse);

      final CategoryBudgetProgress past = progress(10000, 12500);
      expect(past.tone, MonthlyBudgetTone.over);
      expect(past.isOver, isTrue);
      expect(past.overBy, 2500);
      expect(past.remaining, -2500);
    });

    test('80 percent uses integer maths on odd limits', () {
      // 80 percent of 1001 is 800.8, so 800 is still normal and 801 warns.
      expect(progress(1001, 800).tone, MonthlyBudgetTone.normal);
      expect(progress(1001, 801).tone, MonthlyBudgetTone.warning);
    });

    test('fraction is clamped to 0..1, ratio is not', () {
      expect(progress(10000, 0).fraction, 0);
      expect(progress(10000, 2500).fraction, 0.25);
      expect(progress(10000, 20000).fraction, 1);
      expect(progress(10000, 20000).ratio, 2);
    });

    test('equality uses category, limit and spent', () {
      expect(progress(100, 50), progress(100, 50));
      expect(progress(100, 50), isNot(progress(100, 51)));
      expect(progress(100, 50).hashCode, progress(100, 50).hashCode);
    });
  });

  group('computeCategorySpendMap', () {
    final DateTime may = DateTime(2026, 5);

    test('sums expenses of the calendar month only, whole amounts', () {
      final Map<String, int> map = computeCategorySpendMap(
        transactions: <Transaction>[
          exp('a', 100, DateTime(2026, 5, 1)),
          exp('b', 200, DateTime(2026, 5, 31)),
          exp('c', 400, DateTime(2026, 4, 30)),
          exp('d', 800, DateTime(2026, 6, 1)),
          exp('e', 1600, DateTime(2026, 5, 15), categoryId: 'c2'),
        ],
        categories: <Category>[cat('c1', 'A'), cat('c2', 'B')],
        month: may,
      );
      expect(map, <String, int>{'c1': 300, 'c2': 1600});
    });

    test('ignores income, fund moves, settlements, system and uncategorised '
        'rows', () {
      final Map<String, int> map = computeCategorySpendMap(
        transactions: <Transaction>[
          exp('a', 100, DateTime(2026, 5, 5)),
          exp('b', 9, DateTime(2026, 5, 5), type: TransactionType.income),
          exp('c', 9, DateTime(2026, 5, 5), type: TransactionType.fundDeposit),
          exp('d', 9, DateTime(2026, 5, 5), type: TransactionType.settlement),
          exp('e', 9, DateTime(2026, 5, 5), categoryId: 'sys'),
          exp('f', 9, DateTime(2026, 5, 5), categoryId: null),
        ],
        categories: <Category>[
          cat('c1', 'A'),
          cat('sys', 'Settle up', icon: 'wallet'),
        ],
        month: may,
      );
      expect(map, <String, int>{'c1': 100});
    });

    test('can leave out the transaction being edited', () {
      final Map<String, int> map = computeCategorySpendMap(
        transactions: <Transaction>[
          exp('a', 100, DateTime(2026, 5, 5)),
          exp('b', 50, DateTime(2026, 5, 6)),
        ],
        categories: <Category>[cat('c1', 'A')],
        month: may,
        excludingTransactionId: 'b',
      );
      expect(map['c1'], 100);
    });

    test('a month in December ends before January of the next year', () {
      final Map<String, int> map = computeCategorySpendMap(
        transactions: <Transaction>[
          exp('a', 1, DateTime(2026, 12, 31)),
          exp('b', 2, DateTime(2027, 1, 1)),
        ],
        categories: <Category>[cat('c1', 'A')],
        month: DateTime(2026, 12),
      );
      expect(map['c1'], 1);
    });
  });

  group('computeCategoryBudgets', () {
    test('lists only budgeted expense categories, closest to the limit '
        'first', () {
      final List<CategoryBudgetProgress> list = computeCategoryBudgets(
        categories: <Category>[
          cat('low', 'Low', budget: 10000),
          cat('over', 'Over', budget: 10000),
          cat('warn', 'Warn', budget: 10000),
          cat('none', 'None'),
          cat('zero', 'Zero', budget: 0),
          cat('inc', 'Income', budget: 10000, kind: CategoryKind.income),
          cat('sys', 'Settle up', budget: 10000, icon: 'wallet'),
        ],
        transactions: <Transaction>[
          exp('a', 2000, DateTime(2026, 5, 3), categoryId: 'low'),
          exp('b', 15000, DateTime(2026, 5, 3), categoryId: 'over'),
          exp('c', 8500, DateTime(2026, 5, 3), categoryId: 'warn'),
        ],
        month: DateTime(2026, 5),
      );
      expect(list.map((CategoryBudgetProgress p) => p.category.id), <String>[
        'over',
        'warn',
        'low',
      ]);
    });

    test('ties are ordered by spend and then by name', () {
      final List<CategoryBudgetProgress> list = computeCategoryBudgets(
        categories: <Category>[
          cat('b', 'Bravo', budget: 100),
          cat('a', 'Alpha', budget: 100),
          cat('big', 'Big', budget: 1000),
        ],
        transactions: <Transaction>[
          exp('1', 50, DateTime(2026, 5, 3), categoryId: 'a'),
          exp('2', 50, DateTime(2026, 5, 3), categoryId: 'b'),
          exp('3', 500, DateTime(2026, 5, 3), categoryId: 'big'),
        ],
        month: DateTime(2026, 5),
      );
      expect(list.map((CategoryBudgetProgress p) => p.category.id), <String>[
        'big',
        'a',
        'b',
      ]);
    });

    test('a budgeted category with no spending is listed at 0', () {
      final List<CategoryBudgetProgress> list = computeCategoryBudgets(
        categories: <Category>[cat('a', 'A', budget: 500)],
        transactions: const <Transaction>[],
        month: DateTime(2026, 5),
      );
      expect(list.single.spent, 0);
      expect(list.single.limit, 500);
      expect(list.single.tone, MonthlyBudgetTone.normal);
    });

    test('no budgets gives an empty list', () {
      expect(
        computeCategoryBudgets(
          categories: <Category>[cat('a', 'A')],
          transactions: <Transaction>[exp('x', 1, DateTime(2026, 5, 3))],
          month: DateTime(2026, 5),
        ),
        isEmpty,
      );
    });
  });

  test('categoryBudgetAlertKey pads the month and names the threshold', () {
    expect(
      categoryBudgetAlertKey('c1', DateTime(2026, 5, 20), 80),
      'cat_budget_c1_2026-05_80',
    );
    expect(
      categoryBudgetAlertKey('c1', DateTime(2026, 12), 100),
      'cat_budget_c1_2026-12_100',
    );
  });
}
