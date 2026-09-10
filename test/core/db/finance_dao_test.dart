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
  });
}
