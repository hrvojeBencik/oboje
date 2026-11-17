import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> addTransaction(
    String id, {
    required TransactionType type,
    required int amount,
    required Payer paidBy,
    required DateTime occurredOn,
    String? fundId,
    String? categoryId,
    String? recurringRuleId,
  }) {
    return db.financeDao.upsertTransaction(
      TransactionsCompanion.insert(
        id: id,
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        amount: amount,
        type: type,
        paidBy: paidBy,
        occurredOn: occurredOn,
        fundId: Value(fundId),
        categoryId: Value(categoryId),
        recurringRuleId: Value(recurringRuleId),
      ),
    );
  }

  group('FinanceDao', () {
    test('fundBalance sums deposits minus withdrawals, excluding '
        'soft-deleted', () async {
      await addTransaction(
        't1',
        type: TransactionType.fundDeposit,
        amount: 30000,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f1',
      );
      await addTransaction(
        't2',
        type: TransactionType.fundDeposit,
        amount: 30000,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f1',
      );
      await addTransaction(
        't3',
        type: TransactionType.fundWithdrawal,
        amount: 16000,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f1',
      );
      await addTransaction(
        't4',
        type: TransactionType.fundDeposit,
        amount: 99999,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f1',
      );
      await db.financeDao.softDeleteTransaction('t4', now);

      final balance = await db.financeDao.fundBalance('f1');

      expect(balance, 44000);
    });

    test('monthlySpend sums only expense transactions occurring in the '
        'given month', () async {
      await addTransaction(
        't1',
        type: TransactionType.expense,
        amount: 1000,
        paidBy: Payer.shared,
        occurredOn: DateTime(2026, 3, 5),
        categoryId: 'c1',
      );
      await addTransaction(
        't2',
        type: TransactionType.expense,
        amount: 2000,
        paidBy: Payer.shared,
        occurredOn: DateTime(2026, 3, 20),
        categoryId: 'c1',
      );
      await addTransaction(
        't3',
        type: TransactionType.income,
        amount: 5000,
        paidBy: Payer.shared,
        occurredOn: DateTime(2026, 3, 10),
        categoryId: 'c1',
      );
      await addTransaction(
        't4',
        type: TransactionType.expense,
        amount: 9000,
        paidBy: Payer.shared,
        occurredOn: DateTime(2026, 4, 1),
        categoryId: 'c1',
      );

      final spend = await db.financeDao.monthlySpend('p1', DateTime(2026, 3));

      expect(spend, 3000);
    });

    test('settleUp is Σ expense paid by user1 minus Σ expense paid by '
        'user2, ignoring shared', () async {
      await addTransaction(
        't1',
        type: TransactionType.expense,
        amount: 6430,
        paidBy: Payer.user1,
        occurredOn: now,
      );
      await addTransaction(
        't2',
        type: TransactionType.expense,
        amount: 26000,
        paidBy: Payer.user2,
        occurredOn: now,
      );
      await addTransaction(
        't3',
        type: TransactionType.expense,
        amount: 1800,
        paidBy: Payer.shared,
        occurredOn: now,
      );

      final settled = await db.financeDao.settleUp(
        'p1',
        now.subtract(const Duration(days: 1)),
        now.add(const Duration(days: 1)),
      );

      expect(settled, -19570);
    });

    test('settleUp range is half-open: last day in, next period out', () async {
      await addTransaction(
        't1',
        type: TransactionType.expense,
        amount: 1000,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 3, 31),
      );
      await addTransaction(
        't2',
        type: TransactionType.expense,
        amount: 100,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 4, 1),
      );

      final march = await db.financeDao.settleUp(
        'p1',
        DateTime(2026, 3),
        DateTime(2026, 4),
      );
      expect(march, 1000);
    });

    test('two transactions sharing (recurringRuleId, occurredOn) violate '
        'the partial unique index', () async {
      await addTransaction(
        't1',
        type: TransactionType.expense,
        amount: 1000,
        paidBy: Payer.shared,
        occurredOn: now,
        recurringRuleId: 'r1',
      );

      await expectLater(
        addTransaction(
          't2',
          type: TransactionType.expense,
          amount: 2000,
          paidBy: Payer.shared,
          occurredOn: now,
          recurringRuleId: 'r1',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('watchFundBalances groups by fund, excluding soft-deleted', () async {
      await addTransaction(
        't1',
        type: TransactionType.fundDeposit,
        amount: 10000,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f1',
      );
      await addTransaction(
        't2',
        type: TransactionType.fundWithdrawal,
        amount: 4000,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f1',
      );
      await addTransaction(
        't3',
        type: TransactionType.fundDeposit,
        amount: 5000,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f2',
      );
      await addTransaction(
        't4',
        type: TransactionType.fundDeposit,
        amount: 99999,
        paidBy: Payer.shared,
        occurredOn: now,
        fundId: 'f2',
      );
      await db.financeDao.softDeleteTransaction('t4', now);

      final balances = await db.financeDao.watchFundBalances('p1').first;

      expect(balances, {'f1': 6000, 'f2': 5000});
    });

    test('countTransactionsForCategory counts only non-deleted rows', () async {
      await addTransaction(
        't1',
        type: TransactionType.expense,
        amount: 1000,
        paidBy: Payer.shared,
        occurredOn: now,
        categoryId: 'c1',
      );
      await addTransaction(
        't2',
        type: TransactionType.expense,
        amount: 2000,
        paidBy: Payer.shared,
        occurredOn: now,
        categoryId: 'c1',
      );
      await db.financeDao.softDeleteTransaction('t2', now);

      expect(await db.financeDao.countTransactionsForCategory('c1'), 1);
      expect(await db.financeDao.countTransactionsForCategory('c2'), 0);
    });

    test('tryInsertMaterialized returns false and skips the write when the '
        '(recurring_rule_id, occurred_on) pair already exists', () async {
      Future<bool> tryInsert(String id, int amount) {
        return db.financeDao.tryInsertMaterialized(
          TransactionsCompanion.insert(
            id: id,
            partnershipId: 'p1',
            createdBy: 'u1',
            createdAt: now,
            updatedAt: now,
            amount: amount,
            type: TransactionType.expense,
            paidBy: Payer.shared,
            occurredOn: now,
            recurringRuleId: const Value('r1'),
          ),
        );
      }

      expect(await tryInsert('t1', 1000), isTrue);
      expect(await tryInsert('t2', 2000), isFalse);

      final rows = await db.select(db.transactions).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, 't1');
      final pending = await db.outboxDao.pending(limit: 10);
      expect(
        pending.where((r) => r.targetTable == 'transactions'),
        hasLength(1),
      );
    });

    test(
      'watchTransactions bounded by [from, toExclusive) is a half-open '
      'month: first-day 00:00 in, next-month 00:00 out, last day in',
      () async {
        for (final (String id, DateTime on) in [
          ('before', DateTime(2026, 2, 28, 23, 59)),
          ('first', DateTime(2026, 3, 1)),
          ('last', DateTime(2026, 3, 31)),
          ('next', DateTime(2026, 4, 1)),
        ]) {
          await addTransaction(
            id,
            type: TransactionType.expense,
            amount: 100,
            paidBy: Payer.user1,
            occurredOn: on,
          );
        }

        final rows = await db.financeDao
            .watchTransactions(
              'p1',
              from: DateTime(2026, 3),
              toExclusive: DateTime(2026, 4),
            )
            .first;
        expect(rows.map((r) => r.id).toSet(), {'first', 'last'});
      },
    );
  });
}
