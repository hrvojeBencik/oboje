import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/daos/finance_dao.dart';

void main() {
  late AppDatabase db;
  final DateTime now = DateTime.utc(2026, 6, 15);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertTx({
    required String id,
    required int amount,
    required DateTime occurredOn,
    TransactionType type = TransactionType.expense,
    String? categoryId = 'c1',
    DateTime? deletedAt,
    String partnershipId = 'p1',
  }) {
    return db.financeDao.upsertTransaction(
      TransactionsCompanion.insert(
        id: id,
        partnershipId: partnershipId,
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        deletedAt: Value(deletedAt),
        amount: amount,
        type: type,
        categoryId: Value(categoryId),
        paidBy: Payer.user1,
        occurredOn: occurredOn,
      ),
    );
  }

  test(
    'watchMonthlyTotals includes zero months, ignores deleted/non-expense/'
    'excluded rows, and keeps 1st-of-month expenses in their local month',
    () async {
      // 6 months: Jan..Jun 2026.
      // Jan: 1st at local midnight -> must stay in Jan!
      await insertTx(id: 't1', amount: 1500, occurredOn: DateTime(2026, 1, 1));
      // Jan: second expense in another category.
      await insertTx(
        id: 't2',
        amount: 2500,
        occurredOn: DateTime(2026, 1, 20),
        categoryId: 'c2',
      );
      // Feb: no expenses (zero month).
      // Mar: income, settlement, fund deposit, soft-deleted, system category.
      await insertTx(
        id: 't3',
        amount: 9900,
        occurredOn: DateTime(2026, 3, 5),
        type: TransactionType.income,
      );
      await insertTx(
        id: 't4',
        amount: 5000,
        occurredOn: DateTime(2026, 3, 6),
        type: TransactionType.settlement,
      );
      await insertTx(
        id: 't5',
        amount: 3000,
        occurredOn: DateTime(2026, 3, 7),
        type: TransactionType.fundDeposit,
      );
      await insertTx(
        id: 't6',
        amount: 4000,
        occurredOn: DateTime(2026, 3, 8),
        deletedAt: now,
      );
      await insertTx(
        id: 't7',
        amount: 7000,
        occurredOn: DateTime(2026, 3, 9),
        categoryId: 'sys',
      );
      // May: valid expense.
      await insertTx(id: 't8', amount: 6000, occurredOn: DateTime(2026, 5, 31));
      // Other partnership: ignored.
      await insertTx(
        id: 't9',
        amount: 8800,
        occurredOn: DateTime(2026, 6, 1),
        partnershipId: 'p2',
      );

      final List<MonthlyTotal> all = await db.financeDao
          .watchMonthlyTotals(
            'p1',
            fromMonth: DateTime(2026, 1),
            monthCount: 6,
            excludedCategoryIds: const <String>{'sys'},
          )
          .first;

      expect(all, hasLength(6));
      expect(all[0], (month: DateTime(2026, 1), total: 4000));
      expect(all[1], (month: DateTime(2026, 2), total: 0));
      expect(all[2], (month: DateTime(2026, 3), total: 0));
      expect(all[3], (month: DateTime(2026, 4), total: 0));
      expect(all[4], (month: DateTime(2026, 5), total: 6000));
      expect(all[5], (month: DateTime(2026, 6), total: 0));

      // Filtered to c1 only.
      final List<MonthlyTotal> filtered = await db.financeDao
          .watchMonthlyTotals(
            'p1',
            fromMonth: DateTime(2026, 1),
            monthCount: 6,
            categoryId: 'c1',
            excludedCategoryIds: const <String>{'sys'},
          )
          .first;
      expect(filtered[0], (month: DateTime(2026, 1), total: 1500));
      expect(filtered[4], (month: DateTime(2026, 5), total: 6000));
    },
  );
}
