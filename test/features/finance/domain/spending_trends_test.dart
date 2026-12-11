import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/spending_trends.dart';

Category cat(String id, String name, {String icon = 'cart'}) => Category(
  id: id,
  name: name,
  icon: icon,
  color: '#4A6B5D',
  kind: CategoryKind.expense,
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

void main() {
  final DateTime june = DateTime(2026, 6);
  final List<Category> cats = <Category>[
    cat('c1', 'Groceries'),
    cat('c2', 'Dining'),
    cat('sys', 'Settle up', icon: 'wallet'),
  ];

  SpendingTrends compute(
    List<Transaction> txs, {
    int range = 6,
    String? selected,
    DateTime? focus,
    List<Category>? categories,
  }) => computeSpendingTrends(
    expenses: txs,
    categories: categories ?? cats,
    currentMonth: june,
    rangeMonths: range,
    selectedCategoryId: selected,
    focusMonth: focus,
  );

  group('months', () {
    test(
      '6 and 12 ranges end at the current month and include empty months',
      () {
        final SpendingTrends six = compute(<Transaction>[
          exp('a', 1000, DateTime(2026, 6, 5)),
          exp('b', 500, DateTime(2026, 2, 10)),
        ]);
        expect(six.months.map((MonthlySpend m) => m.month), <DateTime>[
          DateTime(2026, 1),
          DateTime(2026, 2),
          DateTime(2026, 3),
          DateTime(2026, 4),
          DateTime(2026, 5),
          DateTime(2026, 6),
        ]);
        expect(six.months.map((MonthlySpend m) => m.total), <int>[
          0,
          500,
          0,
          0,
          0,
          1000,
        ]);

        final SpendingTrends twelve = compute(<Transaction>[
          exp('a', 1000, DateTime(2026, 6, 5)),
          exp('c', 300, DateTime(2025, 7, 1)),
        ], range: 12);
        expect(twelve.months, hasLength(12));
        expect(twelve.months.first.month, DateTime(2025, 7));
        expect(twelve.months.first.total, 300);
        expect(twelve.months.last.month, DateTime(2026, 6));
        expect(twelve.peak, 1000);
      },
    );

    test('range crosses the year boundary', () {
      final SpendingTrends t = computeSpendingTrends(
        expenses: <Transaction>[exp('a', 100, DateTime(2025, 12, 31))],
        categories: cats,
        currentMonth: DateTime(2026, 2),
        rangeMonths: 6,
      );
      expect(t.months.first.month, DateTime(2025, 9));
      expect(t.months[3].month, DateTime(2025, 12));
      expect(t.months[3].total, 100);
      expect(t.months.last.month, DateTime(2026, 2));
    });

    test('the 1st and the last day of a month stay in their own month', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 1, DateTime(2026, 5, 1)),
        exp('b', 10, DateTime(2026, 5, 31)),
        exp('c', 100, DateTime(2026, 6, 1)),
        exp('d', 1000, DateTime(2026, 6, 30)),
      ]);
      expect(t.months[4].total, 11);
      expect(t.months[5].total, 1100);
    });

    test('a row with a time of day counts on its calendar day', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 50, DateTime(2026, 5, 31, 23, 59)),
        exp('b', 70, DateTime(2026, 6, 1, 0, 1)),
      ]);
      expect(t.months[4].total, 50);
      expect(t.months[5].total, 70);
    });

    test('expenses outside the range are ignored', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('before', 999, DateTime(2025, 12, 31)),
        exp('after', 999, DateTime(2026, 7, 1)),
        exp('in', 100, DateTime(2026, 1, 1)),
      ]);
      expect(t.months.first.total, 100);
      expect(
        t.months.fold<int>(0, (int s, MonthlySpend m) => s + m.total),
        100,
      );
    });

    test('income, fund moves and settlements never count', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 100, DateTime(2026, 6, 2)),
        exp('b', 9000, DateTime(2026, 6, 2), type: TransactionType.income),
        exp('c', 9000, DateTime(2026, 6, 2), type: TransactionType.fundDeposit),
        exp(
          'd',
          9000,
          DateTime(2026, 6, 2),
          type: TransactionType.fundWithdrawal,
        ),
        exp('e', 9000, DateTime(2026, 6, 2), type: TransactionType.settlement),
      ]);
      expect(t.months.last.total, 100);
    });

    test('the system "Settle up" category is ignored in months and chips', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 100, DateTime(2026, 6, 2)),
        exp('b', 8000, DateTime(2026, 6, 3), categoryId: 'sys'),
      ]);
      expect(t.months.last.total, 100);
      expect(t.topCategories.map((TrendsCategoryOption o) => o.id), <String>[
        'c1',
      ]);
    });

    test('uncategorised expenses count in months but have no chip', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 100, DateTime(2026, 6, 2), categoryId: null),
      ]);
      expect(t.months.last.total, 100);
      expect(t.topCategories, isEmpty);
    });
  });

  group('category filter and chips', () {
    final List<Transaction> txs = <Transaction>[
      exp('a', 400, DateTime(2026, 6, 2), categoryId: 'c1'),
      exp('b', 600, DateTime(2026, 6, 3), categoryId: 'c2'),
      exp('c', 200, DateTime(2026, 4, 3), categoryId: 'c1'),
    ];

    test('filter narrows the bars to one category', () {
      final SpendingTrends t = compute(txs, selected: 'c1');
      expect(t.selectedCategoryId, 'c1');
      expect(t.months.last.total, 400);
      expect(t.months[3].total, 200);
      // From April (the first month with spending) to June: 600 / 3.
      expect(t.average, 200);
      expect(t.averageMonths, 3);
    });

    test('chips are ranked by spend across the range, ignoring the filter', () {
      final SpendingTrends t = compute(txs, selected: 'c1');
      expect(
        t.topCategories.map((TrendsCategoryOption o) => (o.id, o.total)),
        <(String, int)>[('c2', 600), ('c1', 600)],
      );
    });

    test('only the top five categories get a chip, ties broken by name', () {
      final List<Category> many = <Category>[
        for (int i = 1; i <= 7; i++) cat('k$i', 'Cat $i'),
      ];
      final SpendingTrends t = compute(<Transaction>[
        for (int i = 1; i <= 7; i++)
          exp(
            't$i',
            i == 3 || i == 4 ? 500 : (i == 5 ? 400 : i * 100),
            DateTime(2026, 6, 2),
            categoryId: 'k$i',
          ),
      ], categories: many);
      expect(t.topCategories.map((TrendsCategoryOption o) => o.id), <String>[
        'k7',
        'k6',
        'k3',
        'k4',
        'k5',
      ]);
    });

    test('a filter on a category with no spend gives empty bars', () {
      final SpendingTrends t = compute(txs, selected: 'cx');
      expect(t.isEmpty, isTrue);
    });

    test('chips only count spend inside the chosen range', () {
      final List<Transaction> old = <Transaction>[
        exp('a', 100, DateTime(2026, 6, 1), categoryId: 'c1'),
        exp('b', 900, DateTime(2025, 8, 1), categoryId: 'c2'),
      ];
      expect(
        compute(old).topCategories.map((TrendsCategoryOption o) => o.id),
        <String>['c1'],
      );
      expect(
        compute(
          old,
          range: 12,
        ).topCategories.map((TrendsCategoryOption o) => o.id),
        <String>['c2', 'c1'],
      );
    });
  });

  group('average and difference', () {
    test('average is the rounded mean from the first month with spending', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 1000, DateTime(2026, 6, 2)),
        exp('b', 1000, DateTime(2026, 5, 2)),
        exp('c', 1, DateTime(2026, 4, 2)),
      ]);
      expect(t.averageMonths, 3);
      expect(t.average, (2001 / 3).round());

      final SpendingTrends twelve = compute(<Transaction>[
        exp('a', 900, DateTime(2026, 6, 2)),
        exp('b', 900, DateTime(2025, 10, 2)),
      ], range: 12);
      expect(twelve.averageMonths, 9);
      expect(twelve.average, 200);
    });

    test('empty months before the first spending month are not averaged', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 600, DateTime(2026, 5, 2)),
        exp('b', 600, DateTime(2026, 6, 2)),
      ]);
      expect(t.months.take(4).every((MonthlySpend m) => m.total == 0), isTrue);
      expect(t.averageMonths, 2);
      expect(t.average, 600);
      expect(t.comparisonKind, TrendsComparisonKind.same);
    });

    test('a gap month after the first spending month counts as zero', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 600, DateTime(2026, 6, 2)),
        exp('b', 600, DateTime(2026, 3, 2)),
      ]);
      // March, April (gap), May (gap), June.
      expect(t.averageMonths, 4);
      expect(t.average, 300);
      expect(t.comparisonKind, TrendsComparisonKind.more);
      expect(t.differenceFromAverage, 300);
    });

    test('spending in the current month only is too new to compare', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 1000, DateTime(2026, 6, 2)),
      ]);
      expect(t.averageMonths, 1);
      expect(t.comparisonKind, TrendsComparisonKind.tooNew);
      expect(t.isEmpty, isFalse);
    });

    test('this month above the average reads as more', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 4000, DateTime(2026, 6, 2)),
        exp('b', 2000, DateTime(2026, 5, 2)),
      ]);
      expect(t.average, 3000);
      expect(t.comparisonKind, TrendsComparisonKind.more);
      expect(t.differenceFromAverage, 1000);
      expect(t.isEmpty, isFalse);
    });

    test('this month below the average reads as less, with a positive '
        'difference', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 100, DateTime(2026, 6, 2)),
        exp('b', 5900, DateTime(2026, 5, 2)),
      ]);
      expect(t.average, 3000);
      expect(t.comparisonKind, TrendsComparisonKind.less);
      expect(t.differenceFromAverage, 2900);
    });

    test('an empty current month is below the average, not empty', () {
      final SpendingTrends t = compute(<Transaction>[
        exp('a', 600, DateTime(2026, 5, 2)),
      ]);
      expect(t.focusAmount, 0);
      expect(t.average, 300);
      expect(t.comparisonKind, TrendsComparisonKind.less);
      expect(t.differenceFromAverage, 300);
    });

    test('equal to the average reads as same', () {
      final SpendingTrends t = compute(<Transaction>[
        for (int m = 1; m <= 6; m++) exp('m$m', 700, DateTime(2026, m, 3)),
      ]);
      expect(t.comparisonKind, TrendsComparisonKind.same);
      expect(t.differenceFromAverage, 0);
    });

    test('no spending anywhere in the range is empty with a zero average', () {
      final SpendingTrends t = compute(const <Transaction>[]);
      expect(t.comparisonKind, TrendsComparisonKind.empty);
      expect(t.isEmpty, isTrue);
      expect(t.average, 0);
      expect(t.averageMonths, 0);
      expect(t.peak, 0);
      expect(t.months, hasLength(6));
    });
  });

  group('focus month', () {
    final List<Transaction> txs = <Transaction>[
      exp('a', 900, DateTime(2026, 6, 2)),
      exp('b', 300, DateTime(2026, 4, 2)),
    ];

    test('defaults to the current month', () {
      final SpendingTrends t = compute(txs);
      expect(t.focusMonth, june);
      expect(t.currentMonth, june);
      expect(t.focusAmount, 900);
    });

    test('compares the tapped month to the average', () {
      final SpendingTrends t = compute(txs, focus: DateTime(2026, 4, 17));
      expect(t.focusMonth, DateTime(2026, 4));
      expect(t.focusAmount, 300);
      expect(t.average, 400);
      expect(t.comparisonKind, TrendsComparisonKind.less);
      expect(t.differenceFromAverage, 100);
      expect(t.currentMonth, june);
    });

    test('a focus month outside the range falls back to the current month', () {
      expect(compute(txs, focus: DateTime(2025, 1)).focusMonth, june);
      expect(compute(txs, focus: DateTime(2026, 7)).focusMonth, june);
    });

    test('a focus month that is in range for 12 but not for 6 months', () {
      final DateTime focus = DateTime(2025, 10);
      expect(compute(txs, range: 12, focus: focus).focusMonth, focus);
      expect(compute(txs, focus: focus).focusMonth, june);
    });
  });
}
