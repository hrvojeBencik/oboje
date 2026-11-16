import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../tables/outbox.dart';

part 'outbox_dao.g.dart';

/// Manages the queue of local writes waiting to be pushed to the remote
/// store by the sync engine.
@DriftAccessor(tables: [Outbox])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.db);

  /// Queues a write for [tableName]/[rowId]. Called from the other DAOs,
  /// inside the same transaction as the write it records.
  Future<int> enqueue({
    required String tableName,
    required String rowId,
    required OutboxOp op,
    required Map<String, Object?> payload,
  }) {
    return into(outbox).insert(
      OutboxCompanion.insert(
        targetTable: tableName,
        rowId: rowId,
        op: op,
        payload: jsonEncode(payload),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Queues the write that turned [before] (the row's remote JSON before
  /// the write, `null` if the row did not exist) into [after]. A new row is
  /// queued as a full [OutboxOp.upsert]; an edit of an existing row is
  /// queued as an [OutboxOp.update] carrying only `id`, `updated_at` and
  /// the columns whose value changed, so a stale snapshot of the other
  /// columns can never overwrite a partner's concurrent edit.
  Future<int> enqueueWrite({
    required String tableName,
    required String rowId,
    required Map<String, Object?>? before,
    required Map<String, Object?> after,
  }) {
    if (before == null) {
      return enqueue(
        tableName: tableName,
        rowId: rowId,
        op: OutboxOp.upsert,
        payload: after,
      );
    }
    final patch = <String, Object?>{
      for (final entry in after.entries)
        if (entry.key == 'id' ||
            entry.key == 'updated_at' ||
            before[entry.key] != entry.value)
          entry.key: entry.value,
    };
    return enqueue(
      tableName: tableName,
      rowId: rowId,
      op: OutboxOp.update,
      payload: patch,
    );
  }

  /// Pending rows for one row of one table, oldest first.
  Future<List<OutboxRow>> pendingForRow(String tableName, String rowId) {
    return (select(outbox)
          ..where(
            (t) => t.targetTable.equals(tableName) & t.rowId.equals(rowId),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
  }

  /// Rows waiting to be sent, oldest first.
  Future<List<OutboxRow>> pending({int limit = 50}) {
    return (select(outbox)
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(limit))
        .get();
  }

  /// Removes a successfully synced row.
  Future<void> markDone(int seq) {
    return (delete(outbox)..where((t) => t.seq.equals(seq))).go();
  }

  /// Records a failed sync attempt: increments [OutboxRow.attempts] and
  /// stores [error] as [OutboxRow.lastError]. Increments atomically in
  /// SQL so concurrent callers never clobber each other's count.
  Future<void> markFailed(int seq, String error) async {
    await (update(outbox)..where((t) => t.seq.equals(seq))).write(
      OutboxCompanion.custom(
        attempts: outbox.attempts + const Constant(1),
        lastError: Constant(error),
      ),
    );
  }

  /// Number of rows still waiting to be sent, once.
  Future<int> pendingCount() async {
    final countExp = outbox.seq.count();
    final query = selectOnly(outbox)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Number of rows still waiting to be sent.
  Stream<int> watchPendingCount() {
    final countExp = outbox.seq.count();
    final query = selectOnly(outbox)..addColumns([countExp]);
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }
}
