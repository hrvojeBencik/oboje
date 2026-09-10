import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/categories.dart';
import '../tables/funds.dart';
import '../tables/transactions.dart';

part 'finance_dao.g.dart';

/// Reads and writes [Transactions], [Funds] and [Categories], plus the
/// derived values computed from them (fund balance, monthly spend,
/// settle-up). Recurring rules live in [RecurringRulesDao].
///
/// Every write also enqueues an outbox row for the sync engine;
/// `applyRemote*` methods apply incoming remote changes with
/// last-write-wins semantics and never enqueue.
@DriftAccessor(tables: [Transactions, Funds, Categories])
class FinanceDao extends DatabaseAccessor<AppDatabase> with _$FinanceDaoMixin {
  FinanceDao(super.db);

  /// Transactions for [partnershipId], newest first, excluding
  /// soft-deleted, optionally restricted to `[from, to]` (inclusive).
  Stream<List<TransactionRow>> watchTransactions(
    String partnershipId, {
    DateTime? from,
    DateTime? to,
  }) {
    final query = select(transactions)
      ..where(
        (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
      );
    if (from != null) {
      query.where((t) => t.occurredOn.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where((t) => t.occurredOn.isSmallerOrEqualValue(to));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.occurredOn)]);
    return query.watch();
  }

  /// Funds for [partnershipId], excluding soft-deleted.
  Stream<List<FundRow>> watchFunds(String partnershipId) {
    return (select(funds)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  /// Categories for [partnershipId], excluding soft-deleted.
  Stream<List<CategoryRow>> watchCategories(String partnershipId) {
    return (select(categories)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  /// Σ fund_deposit − Σ fund_withdrawal for [fundId], excluding
  /// soft-deleted transactions.
  Future<int> fundBalance(String fundId) async {
    final deposits = await _sumTransactions(
      (t) =>
          t.fundId.equals(fundId) &
          t.type.equalsValue(TransactionType.fundDeposit) &
          t.deletedAt.isNull(),
    );
    final withdrawals = await _sumTransactions(
      (t) =>
          t.fundId.equals(fundId) &
          t.type.equalsValue(TransactionType.fundWithdrawal) &
          t.deletedAt.isNull(),
    );
    return deposits - withdrawals;
  }

  /// Σ expense for [partnershipId] where `occurredOn` falls in [month]'s
  /// calendar month.
  Future<int> monthlySpend(String partnershipId, DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return _sumTransactions(
      (t) =>
          t.partnershipId.equals(partnershipId) &
          t.type.equalsValue(TransactionType.expense) &
          t.deletedAt.isNull() &
          t.occurredOn.isBiggerOrEqualValue(start) &
          t.occurredOn.isSmallerThanValue(end),
    );
  }

  /// `Σ expense paid by user1 − Σ expense paid by user2` for
  /// [partnershipId] within `[from, to]` (inclusive); `shared` is ignored.
  Future<int> settleUp(String partnershipId, DateTime from, DateTime to) async {
    final user1 = await _sumTransactions(
      (t) =>
          t.partnershipId.equals(partnershipId) &
          t.type.equalsValue(TransactionType.expense) &
          t.paidBy.equalsValue(Payer.user1) &
          t.deletedAt.isNull() &
          t.occurredOn.isBiggerOrEqualValue(from) &
          t.occurredOn.isSmallerOrEqualValue(to),
    );
    final user2 = await _sumTransactions(
      (t) =>
          t.partnershipId.equals(partnershipId) &
          t.type.equalsValue(TransactionType.expense) &
          t.paidBy.equalsValue(Payer.user2) &
          t.deletedAt.isNull() &
          t.occurredOn.isBiggerOrEqualValue(from) &
          t.occurredOn.isSmallerOrEqualValue(to),
    );
    return user1 - user2;
  }

  Future<int> _sumTransactions(
    Expression<bool> Function($TransactionsTable t) predicate,
  ) async {
    final amountSum = transactions.amount.sum();
    final query = selectOnly(transactions)
      ..addColumns([amountSum])
      ..where(predicate(transactions));
    final row = await query.getSingle();
    return row.read(amountSum) ?? 0;
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertTransaction(TransactionsCompanion c) async {
    await transaction(() async {
      await into(transactions).insertOnConflictUpdate(c);
      final row = await (select(
        transactions,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'transactions',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the transaction with [id] and enqueues the deletion.
  Future<void> softDeleteTransaction(String id, DateTime now) async {
    await transaction(() async {
      await (update(transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'transactions',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Applies an incoming remote transaction with last-write-wins
  /// semantics. Never enqueues.
  Future<void> applyRemoteTransaction(TransactionRow row) async {
    final existing = await (select(
      transactions,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(transactions).insertOnConflictUpdate(row);
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertFund(FundsCompanion c) async {
    await transaction(() async {
      await into(funds).insertOnConflictUpdate(c);
      final row = await (select(
        funds,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'funds',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the fund with [id] and enqueues the deletion.
  Future<void> softDeleteFund(String id, DateTime now) async {
    await transaction(() async {
      await (update(funds)..where((t) => t.id.equals(id))).write(
        FundsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'funds',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Applies an incoming remote fund with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteFund(FundRow row) async {
    final existing = await (select(
      funds,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(funds).insertOnConflictUpdate(row);
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertCategory(CategoriesCompanion c) async {
    await transaction(() async {
      await into(categories).insertOnConflictUpdate(c);
      final row = await (select(
        categories,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'categories',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the category with [id] and enqueues the deletion.
  Future<void> softDeleteCategory(String id, DateTime now) async {
    await transaction(() async {
      await (update(categories)..where((t) => t.id.equals(id))).write(
        CategoriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'categories',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Applies an incoming remote category with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteCategory(CategoryRow row) async {
    final existing = await (select(
      categories,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(categories).insertOnConflictUpdate(row);
  }
}
