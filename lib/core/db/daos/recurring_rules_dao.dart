import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/recurring_rules.dart';

part 'recurring_rules_dao.g.dart';

/// Reads and writes [RecurringRules]. Split out of [FinanceDao] to keep
/// each DAO file focused on one aggregate.
///
/// Every write also enqueues an outbox row for the sync engine;
/// [applyRemoteRule] applies incoming remote changes with last-write-wins
/// semantics and never enqueues.
@DriftAccessor(tables: [RecurringRules])
class RecurringRulesDao extends DatabaseAccessor<AppDatabase>
    with _$RecurringRulesDaoMixin {
  RecurringRulesDao(super.db);

  /// Active rules for [partnershipId], ordered by next run date,
  /// excluding soft-deleted.
  Stream<List<RecurringRuleRow>> watchActiveRules(String partnershipId) {
    return (select(recurringRules)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.deletedAt.isNull() &
                t.isActive.equals(true),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.nextRunOn)]))
        .watch();
  }

  /// Every rule for [partnershipId] (active and inactive), ordered by
  /// next run date, excluding soft-deleted. For the management screen;
  /// see [watchActiveRules] for materialization.
  Stream<List<RecurringRuleRow>> watchRules(String partnershipId) {
    return (select(recurringRules)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.nextRunOn)]))
        .watch();
  }

  /// The rule with [id], or `null` if it doesn't exist or is
  /// soft-deleted.
  Future<RecurringRuleRow?> getRule(String id) {
    return (select(
      recurringRules,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// Count of non-soft-deleted rules (active or inactive) referencing
  /// category [categoryId], used to refuse deleting a category still in
  /// use.
  Future<int> countRulesForCategory(String categoryId) async {
    final count = countAll();
    final query = selectOnly(recurringRules)
      ..addColumns([count])
      ..where(
        recurringRules.categoryId.equals(categoryId) &
            recurringRules.deletedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Count of non-soft-deleted rules (active or inactive) referencing
  /// fund [fundId], used to refuse deleting a fund still in use.
  Future<int> countRulesForFund(String fundId) async {
    final count = countAll();
    final query = selectOnly(recurringRules)
      ..addColumns([count])
      ..where(
        recurringRules.fundId.equals(fundId) &
            recurringRules.deletedAt.isNull(),
      );
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Active, non-deleted rules for [partnershipId] whose `nextRunOn` is on
  /// or before [today] — due for materialization.
  Future<List<RecurringRuleRow>> due(String partnershipId, DateTime today) {
    return (select(recurringRules)..where(
          (t) =>
              t.partnershipId.equals(partnershipId) &
              t.deletedAt.isNull() &
              t.isActive.equals(true) &
              t.nextRunOn.isSmallerOrEqualValue(today),
        ))
        .get();
  }

  /// Advances the rule's `nextRunOn` to [nextRunOn] (past every occurrence
  /// materialized for it) and enqueues the upsert.
  Future<void> markRun(String id, DateTime nextRunOn, DateTime now) async {
    final before = await (select(
      recurringRules,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    await (update(recurringRules)..where((t) => t.id.equals(id))).write(
      RecurringRulesCompanion(
        nextRunOn: Value(nextRunOn),
        updatedAt: Value(now),
      ),
    );
    final row = await (select(
      recurringRules,
    )..where((t) => t.id.equals(id))).getSingle();
    await db.outboxDao.enqueueWrite(
      tableName: 'recurring_rules',
      rowId: row.id,
      before: before?.toRemoteJson(),
      after: row.toRemoteJson(),
    );
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertRule(RecurringRulesCompanion c) async {
    await transaction(() async {
      final before = await (select(
        recurringRules,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(recurringRules).insertOnConflictUpdate(c);
      final row = await (select(
        recurringRules,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'recurring_rules',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the rule with [id] and enqueues the deletion.
  Future<void> softDeleteRule(String id, DateTime now) async {
    await transaction(() async {
      await (update(recurringRules)..where((t) => t.id.equals(id))).write(
        RecurringRulesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'recurring_rules',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Applies an incoming remote rule with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteRule(
    RecurringRuleRow row, {
    bool force = false,
  }) async {
    final existing = await (select(
      recurringRules,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(recurringRules).insertOnConflictUpdate(row);
  }
}
