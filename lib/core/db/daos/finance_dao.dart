import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../date_only.dart';
import '../remote_json.dart';
import '../sqlite_errors.dart';
import '../tables/categories.dart';
import '../tables/funds.dart';
import '../tables/transactions.dart';

part 'finance_dao.g.dart';

/// One calendar month's expense total (minor units). [month] is the 1st of
/// the month at local midnight.
typedef MonthlyTotal = ({DateTime month, int total});

/// Reads and writes [Transactions], [Funds] and [Categories], plus the
/// derived values computed from them (fund balance, monthly
/// spend). Recurring rules live in [RecurringRulesDao].
///
/// Every write also enqueues an outbox row for the sync engine;
/// `applyRemote*` methods apply incoming remote changes with
/// last-write-wins semantics and never enqueue.
@DriftAccessor(tables: [Transactions, Funds, Categories])
class FinanceDao extends DatabaseAccessor<AppDatabase> with _$FinanceDaoMixin {
  FinanceDao(super.db);

  /// Transactions for [partnershipId], newest first, excluding
  /// soft-deleted, optionally restricted to `[from, to]` (inclusive), before
  /// [toExclusive] (half-open, for calendar periods) and/or
  /// by [categoryId], [fundId] or [paidBy]. A `settlement` (1.0's "Settle
  /// up" transfer) is only returned when [categoryId] is `null`; the
  /// repository hides those too, but sync and the month summary read
  /// them here.
  Stream<List<TransactionRow>> watchTransactions(
    String partnershipId, {
    DateTime? from,
    DateTime? to,
    DateTime? toExclusive,
    String? categoryId,
    String? fundId,
    Payer? paidBy,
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
    if (toExclusive != null) {
      query.where((t) => t.occurredOn.isSmallerThanValue(toExclusive));
    }
    if (categoryId != null) {
      query.where(
        (t) =>
            t.categoryId.equals(categoryId) &
            t.type.equalsValue(TransactionType.settlement).not(),
      );
    }
    if (fundId != null) {
      query.where((t) => t.fundId.equals(fundId));
    }
    if (paidBy != null) {
      query.where((t) => t.paidBy.equalsValue(paidBy));
    }
    query.orderBy([
      (t) => OrderingTerm.desc(t.occurredOn),
      (t) => OrderingTerm.desc(t.createdAt),
    ]);
    return query.watch();
  }

  /// Expenses entered by [userId] in [partnershipId] since [since], newest
  /// first, capped at [limit] in SQL, each with its category's name (null
  /// if the category is gone). Excludes soft-deleted rows, rows
  /// materialized from a recurring rule (nobody "logged" those), and every
  /// other transaction type. Feeds Home's "Recent activity".
  Stream<List<({TransactionRow transaction, String? categoryName})>>
  watchExpensesCreatedBy(
    String partnershipId,
    String userId,
    DateTime since, {
    required int limit,
  }) {
    final query =
        select(transactions).join([
            leftOuterJoin(
              categories,
              categories.id.equalsExp(transactions.categoryId),
            ),
          ])
          ..where(
            transactions.partnershipId.equals(partnershipId) &
                transactions.createdBy.equals(userId) &
                transactions.createdAt.isBiggerOrEqualValue(since) &
                transactions.type.equalsValue(TransactionType.expense) &
                transactions.recurringRuleId.isNull() &
                transactions.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(transactions.createdAt)])
          ..limit(limit);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            transaction: row.readTable(transactions),
            categoryName: row.read(categories.name),
          ),
      ],
    );
  }

  /// One-shot read of non-deleted transactions for [partnershipId],
  /// optionally bounded to `[from, toExclusive)`. Used by CSV export instead
  /// of `.watch().first`.
  Future<List<TransactionRow>> getTransactionsInRange(
    String partnershipId, {
    DateTime? from,
    DateTime? toExclusive,
  }) {
    final query = select(transactions)
      ..where(
        (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
      );
    if (from != null) {
      query.where((t) => t.occurredOn.isBiggerOrEqualValue(from));
    }
    if (toExclusive != null) {
      query.where((t) => t.occurredOn.isSmallerThanValue(toExclusive));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.occurredOn),
      (t) => OrderingTerm.asc(t.createdAt),
    ]);
    return query.get();
  }

  /// One-shot read of non-deleted categories for [partnershipId].
  Future<List<CategoryRow>> getCategories(String partnershipId) {
    return (select(categories)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  /// One-shot read of non-deleted funds for [partnershipId].
  Future<List<FundRow>> getFunds(String partnershipId) {
    return (select(funds)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  /// The transaction with [id], or `null` if it doesn't exist or is
  /// soft-deleted. Prefer this over `watchTransaction(id).first` for a
  /// single read (see `ListsDao.getList` for why).
  Future<TransactionRow?> getTransaction(String id) {
    return (select(
      transactions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// The transaction with [id], live, or `null` once it doesn't exist or
  /// is soft-deleted.
  Stream<TransactionRow?> watchTransaction(String id) {
    return (select(transactions)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  /// Count of non-soft-deleted transactions referencing category [id],
  /// used to refuse deleting a category still in use.
  Future<int> countTransactionsForCategory(String id) async {
    final count = countAll();
    final query = selectOnly(transactions)
      ..addColumns([count])
      ..where(
        transactions.categoryId.equals(id) & transactions.deletedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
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

  /// How many funds of [partnershipId] have a savings goal (a target
  /// amount), excluding soft-deleted ones and [excludingFundId].
  Future<int> countGoals(
    String partnershipId, {
    String? excludingFundId,
  }) async {
    final rows =
        await (select(funds)..where(
              (t) =>
                  t.partnershipId.equals(partnershipId) &
                  t.deletedAt.isNull() &
                  t.targetAmount.isNotNull() &
                  (excludingFundId == null
                      ? const Constant(true)
                      : t.id.equals(excludingFundId).not()),
            ))
            .get();
    return rows.length;
  }

  /// The fund with [id], or `null` if it doesn't exist or is soft-deleted.
  Future<FundRow?> getFund(String id) {
    return (select(
      funds,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// The fund with [id], live, or `null` once it doesn't exist or is
  /// soft-deleted.
  Stream<FundRow?> watchFund(String id) {
    return (select(funds)..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  /// Live balance (Σ deposits − Σ withdrawals) per fund id within
  /// [partnershipId], excluding soft-deleted transactions. A fund with no
  /// transactions yet has no entry in the returned map.
  Stream<Map<String, int>> watchFundBalances(String partnershipId) {
    final deposits = coalesce([
      transactions.amount.sum(
        filter: transactions.type.equalsValue(TransactionType.fundDeposit),
      ),
      const Constant(0),
    ]);
    final withdrawals = coalesce([
      transactions.amount.sum(
        filter: transactions.type.equalsValue(TransactionType.fundWithdrawal),
      ),
      const Constant(0),
    ]);

    final query = selectOnly(transactions)
      ..addColumns([transactions.fundId, deposits, withdrawals])
      ..where(
        transactions.partnershipId.equals(partnershipId) &
            transactions.deletedAt.isNull() &
            transactions.fundId.isNotNull(),
      )
      ..groupBy([transactions.fundId]);

    return query.watch().map(
      (rows) => {
        for (final row in rows)
          row.read(transactions.fundId)!:
              (row.read(deposits) ?? 0) - (row.read(withdrawals) ?? 0),
      },
    );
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

  /// The category with [id], or `null` if it doesn't exist or is
  /// soft-deleted.
  Future<CategoryRow?> getCategory(String id) {
    return (select(
      categories,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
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

  /// Non-deleted expense rows for [partnershipId] in the half-open local
  /// range `[from, toExclusive)`, optionally narrowed to [categoryId]. One
  /// range query backing spending trends.
  Stream<List<TransactionRow>> watchExpensesInRange(
    String partnershipId, {
    required DateTime from,
    required DateTime toExclusive,
    String? categoryId,
  }) {
    final query = select(transactions)
      ..where(
        (t) =>
            t.partnershipId.equals(partnershipId) &
            t.deletedAt.isNull() &
            t.type.equalsValue(TransactionType.expense) &
            t.occurredOn.isBiggerOrEqualValue(from) &
            t.occurredOn.isSmallerThanValue(toExclusive),
      );
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.occurredOn)]);
    return query.watch();
  }

  /// Monthly expense totals across [monthCount] calendar months starting at
  /// [fromMonth] (inclusive). Uses one SQL range query and groups by local
  /// `(year, month)` in Dart so `occurred_on` (local midnight) is never
  /// shifted across month boundaries by UTC SQL formatting. Empty months
  /// emit with `total: 0`.
  Stream<List<MonthlyTotal>> watchMonthlyTotals(
    String partnershipId, {
    required DateTime fromMonth,
    required int monthCount,
    String? categoryId,
    Set<String> excludedCategoryIds = const <String>{},
  }) {
    final DateTime start = DateTime(fromMonth.year, fromMonth.month);
    final DateTime end = DateTime(fromMonth.year, fromMonth.month + monthCount);
    return watchExpensesInRange(
      partnershipId,
      from: start,
      toExclusive: end,
      categoryId: categoryId,
    ).map((List<TransactionRow> rows) {
      final Map<(int, int), int> sums = <(int, int), int>{};
      for (final TransactionRow row in rows) {
        if (excludedCategoryIds.contains(row.categoryId)) continue;
        final DateTime day = dateOnly(row.occurredOn);
        final (int, int) key = (day.year, day.month);
        sums[key] = (sums[key] ?? 0) + row.amount;
      }
      return <MonthlyTotal>[
        for (int i = 0; i < monthCount; i++)
          () {
            final DateTime m = DateTime(start.year, start.month + i);
            return (month: m, total: sums[(m.year, m.month)] ?? 0);
          }(),
      ];
    });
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
      final before = await (select(
        transactions,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(transactions).insertOnConflictUpdate(c);
      final row = await (select(
        transactions,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'transactions',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Inserts a transaction materialized from a recurring rule occurrence
  /// and enqueues the outbox upsert. Returns `false` without writing
  /// anything when a transaction for the same `(recurring_rule_id,
  /// occurred_on)` pair already exists — the unique index makes
  /// re-materializing the same occurrence a no-op — `true` otherwise.
  /// Rethrows any other constraint failure.
  Future<bool> tryInsertMaterialized(TransactionsCompanion c) async {
    try {
      await into(transactions).insert(c);
    } catch (e) {
      // The app's database runs in a background isolate, so the
      // violation arrives wrapped in a DriftRemoteException: match the
      // cause, not the type (see `isUniqueViolation`).
      if (isUniqueViolation(e)) return false;
      rethrow;
    }
    final row = await (select(
      transactions,
    )..where((t) => t.id.equals(c.id.value))).getSingle();
    await db.outboxDao.enqueue(
      tableName: 'transactions',
      rowId: row.id,
      op: OutboxOp.upsert,
      payload: row.toRemoteJson(),
    );
    return true;
  }

  /// Soft-deletes the transaction with [id] and enqueues the deletion,
  /// together with its receipt photos.
  Future<void> softDeleteTransaction(String id, DateTime now) async {
    await transaction(() async {
      await db.attachmentsDao.softDeleteForParent(
        AttachmentParent.transaction,
        id,
        now,
      );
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
  Future<void> applyRemoteTransaction(
    TransactionRow row, {
    bool force = false,
  }) async {
    final existing = await (select(
      transactions,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await transaction(() async {
      final ruleId = row.recurringRuleId;
      if (ruleId != null) await _dropLocalDuplicates(row.id, ruleId, row);
      await into(transactions).insertOnConflictUpdate(row);
    });
  }

  /// Removes local rows for the same recurring occurrence as [row] under
  /// another id. Older builds gave materialized transactions random ids,
  /// so a device can hold its own copy of an occurrence that the server
  /// already has under the partner's id. The server enforces the same
  /// unique `(recurring_rule_id, occurred_on)` index, so the local copy
  /// never got there and the incoming row is the one both partners see.
  /// Without this the insert below violates the index and aborts the
  /// whole pull.
  Future<void> _dropLocalDuplicates(
    String keepId,
    String ruleId,
    TransactionRow row,
  ) async {
    final duplicates =
        await (select(transactions)..where(
              (t) =>
                  t.recurringRuleId.equals(ruleId) &
                  t.occurredOn.equals(row.occurredOn) &
                  t.id.equals(keepId).not(),
            ))
            .get();
    for (final duplicate in duplicates) {
      await (delete(
        transactions,
      )..where((t) => t.id.equals(duplicate.id))).go();
      for (final pending in await db.outboxDao.pendingForRow(
        'transactions',
        duplicate.id,
      )) {
        await db.outboxDao.markDone(pending.seq);
      }
    }
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertFund(FundsCompanion c) async {
    await transaction(() async {
      final before = await (select(
        funds,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(funds).insertOnConflictUpdate(c);
      final row = await (select(
        funds,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'funds',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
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
  Future<void> applyRemoteFund(FundRow row, {bool force = false}) async {
    final existing = await (select(
      funds,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(funds).insertOnConflictUpdate(row);
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertCategory(CategoriesCompanion c) async {
    await transaction(() async {
      final before = await (select(
        categories,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(categories).insertOnConflictUpdate(c);
      final row = await (select(
        categories,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'categories',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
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
  Future<void> applyRemoteCategory(
    CategoryRow row, {
    bool force = false,
  }) async {
    final existing = await (select(
      categories,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(categories).insertOnConflictUpdate(row);
  }
}
