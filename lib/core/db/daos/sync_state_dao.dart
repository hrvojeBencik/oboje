import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_state.dart';

part 'sync_state_dao.g.dart';

/// Tracks the last successful pull timestamp per synced table, so the
/// sync engine knows where to resume from.
@DriftAccessor(tables: [SyncState])
class SyncStateDao extends DatabaseAccessor<AppDatabase>
    with _$SyncStateDaoMixin {
  SyncStateDao(super.db);

  /// The last successful pull timestamp for [tableName], or null if it
  /// has never been synced.
  Future<DateTime?> lastPulledAt(String tableName) async {
    final row = await (select(
      syncState,
    )..where((t) => t.targetTable.equals(tableName))).getSingleOrNull();
    return row?.lastPulledAt;
  }

  /// Records [at] as the last successful pull timestamp for [tableName],
  /// overwriting any previous value.
  Future<void> setLastPulledAt(String tableName, DateTime at) {
    return into(syncState).insertOnConflictUpdate(
      SyncStateCompanion.insert(
        targetTable: tableName,
        lastPulledAt: Value(at),
      ),
    );
  }
}
