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

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertRule(RecurringRulesCompanion c) async {
    await transaction(() async {
      await into(recurringRules).insertOnConflictUpdate(c);
      final row = await (select(
        recurringRules,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'recurring_rules',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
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
  Future<void> applyRemoteRule(RecurringRuleRow row) async {
    final existing = await (select(
      recurringRules,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(recurringRules).insertOnConflictUpdate(row);
  }
}
