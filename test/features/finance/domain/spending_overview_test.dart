import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/spending_overview.dart';

Transaction _t(
  String id,
  int amount, {
  TransactionType type = TransactionType.expense,
  String? categoryId = 'groceries',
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
  final DateTime march = DateTime(2026, 3);

  group('computeSpendingOverview', () {
    test('counts expenses only and skips excluded categories', () {
      final SpendingOverview o = computeSpendingOverview(
        [
          _t('e1', 1000),
          _t('income', 5000, type: TransactionType.income),
          _t('dep', 700, type: TransactionType.fundDeposit, categoryId: null),
          _t('wd', 800, type: TransactionType.fundWithdrawal, categoryId: null),
          _t('settle', 900, type: TransactionType.settlement),
          _t('hidden', 400, categoryId: 'settle-cat'),
        ],
        march,
        excludedCategoryIds: {'settle-cat'},
      );
      expect(o.total, 1000);
      expect(o.expenseCount, 1);
      expect(o.categories.single.categoryId, 'groceries');
    });

    test(
      'half-open month: last day 23:59 in, first of next month 00:00 out',
      () {
        final SpendingOverview o = computeSpendingOverview([
          _t('first', 100, on: DateTime(2026, 3, 1, 0, 0)),
          _t('last', 200, on: DateTime(2026, 3, 31, 23, 59)),
          _t('next', 400, on: DateTime(2026, 4, 1, 0, 0)),
          _t('before', 800, on: DateTime(2026, 2, 28, 23, 59)),
        ], march);
        expect(o.total, 300);
        expect(o.byDay.length, 31);
        expect(o.byDay[0], 100);
        expect(o.byDay[30], 200);
      },
    );

    test('ranks categories by amount and splits payers', () {
      final SpendingOverview o = computeSpendingOverview([
        _t('a', 300, categoryId: 'small', paidBy: Payer.user2),
        _t('b', 900, categoryId: 'big'),
        _t('c', 100, categoryId: 'big', paidBy: Payer.shared),
      ], march);
      expect(o.categories.map((c) => c.categoryId), ['big', 'small']);
      expect(o.categories.first.amount, 1000);
      expect(o.paidByUser1, 900);
      expect(o.paidByUser2, 300);
      expect(o.paidShared, 100);
    });

    test('empty input is empty', () {
      final SpendingOverview o = computeSpendingOverview([], march);
      expect(o.isEmpty, isTrue);
      expect(o.categories, isEmpty);
      expect(o.byDay.length, 31);
    });
  });

  group('allocatePercents', () {
    test('thirds add up to exactly 100', () {
      final List<int> p = allocatePercents([1, 1, 1]);
      expect(p.fold<int>(0, (a, b) => a + b), 100);
      expect(p, [34, 33, 33]);
    });

    test('always sums to 100 for awkward amounts', () {
      for (final List<int> amounts in [
        [1, 2, 3, 4, 5, 6, 7],
        [999, 1],
        [333, 333, 334],
        [5],
        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
      ]) {
        expect(allocatePercents(amounts).fold<int>(0, (a, b) => a + b), 100);
      }
    });

    test('zero total gives zeros', () {
      expect(allocatePercents([0, 0]), [0, 0]);
      expect(allocatePercents([]), isEmpty);
    });
  });

  group('compareSpending', () {
    SpendingOverview month(int amount, DateTime m) => computeSpendingOverview([
      if (amount > 0) _t('x', amount, on: DateTime(m.year, m.month, 5)),
    ], m);
    final DateTime feb = DateTime(2026, 2);

    test('first month when the previous has no expenses', () {
      expect(
        compareSpending(month(500, march), month(0, feb)),
        isA<FirstMonth>(),
      );
    });

    test('less, more and same', () {
      final SpendComparison less = compareSpending(
        month(8000, march),
        month(20000, feb),
      );
      expect((less as SpendLess).difference, 12000);
      final SpendComparison more = compareSpending(
        month(20000, march),
        month(12000, feb),
      );
      expect((more as SpendMore).difference, 8000);
      expect(
        compareSpending(month(100, march), month(100, feb)),
        isA<SpendSame>(),
      );
    });
  });
}
