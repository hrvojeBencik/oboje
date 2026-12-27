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

  /// Marker row name for the owner record; the user id follows the prefix.
  /// The owner lives in this table (rather than a new one) so it is stored
  /// in the same database it describes, needs no schema migration, and is
  /// removed by `AppDatabase.clearAll` together with the data it guards.
  /// Nothing else reads rows with this prefix: pulls look rows up by their
  /// exact synced table name.
  static const String _ownerPrefix = '_owner:';

  /// The id of the user the local data was recorded for, or null if none
  /// has been recorded (empty database, or data from before owner
  /// tracking).
  Future<String?> ownerUserId() async {
    final rows = await (select(
      syncState,
    )..where((t) => t.targetTable.like('$_ownerPrefix%'))).get();
    if (rows.isEmpty) return null;
    return rows.first.targetTable.substring(_ownerPrefix.length);
  }

  /// Records [userId] as the sole owner of the local data.
  Future<void> setOwnerUserId(String userId) {
    return transaction(() async {
      await (delete(
        syncState,
      )..where((t) => t.targetTable.like('$_ownerPrefix%'))).go();
      await into(
        syncState,
      ).insert(SyncStateCompanion.insert(targetTable: '$_ownerPrefix$userId'));
    });
  }

  /// Marker row name for the partnership the synced rows belong to; same
  /// storage trick as [_ownerPrefix].
  static const String _partnershipPrefix = '_partnership:';

  /// The id of the partnership the local synced rows and pull timestamps
  /// were recorded for, or null if none has been recorded (empty database,
  /// or data from before this was tracked).
  Future<String?> syncedPartnershipId() async {
    final rows = await (select(
      syncState,
    )..where((t) => t.targetTable.like('$_partnershipPrefix%'))).get();
    if (rows.isEmpty) return null;
    return rows.first.targetTable.substring(_partnershipPrefix.length);
  }

  /// Records [partnershipId] as the one the local synced rows belong to.
  Future<void> setSyncedPartnershipId(String partnershipId) {
    return transaction(() async {
      await (delete(
        syncState,
      )..where((t) => t.targetTable.like('$_partnershipPrefix%'))).go();
      await into(syncState).insert(
        SyncStateCompanion.insert(
          targetTable: '$_partnershipPrefix$partnershipId',
        ),
      );
    });
  }

  /// Removes the owner record.
  Future<void> clearOwnerUserId() => _deleteMarkers(_ownerPrefix);

  /// Removes the record of which partnership the rows belong to.
  Future<void> clearSyncedPartnershipId() => _deleteMarkers(_partnershipPrefix);

  Future<void> _deleteMarkers(String prefix) async {
    await (delete(
      syncState,
    )..where((t) => t.targetTable.like('$prefix%'))).go();
  }

  /// Marker row name for "the local data is a guest space" (no account yet);
  /// the device-made user id follows. Same storage trick as [_ownerPrefix].
  /// While it exists, only adopting, discarding or erasing the guest space
  /// may remove its rows (see `GuestSpaceService`).
  static const String _guestPrefix = '_guest:';

  /// The id of the guest the local data belongs to, or null when it is not a
  /// guest space.
  Future<String?> guestUserId() async {
    final rows = await (select(
      syncState,
    )..where((t) => t.targetTable.like('$_guestPrefix%'))).get();
    if (rows.isEmpty) return null;
    return rows.first.targetTable.substring(_guestPrefix.length);
  }

  /// Records that the local data is the guest space of [userId].
  Future<void> setGuestUserId(String userId) {
    return transaction(() async {
      await clearGuestUserId();
      await into(
        syncState,
      ).insert(SyncStateCompanion.insert(targetTable: '$_guestPrefix$userId'));
    });
  }

  /// Removes the guest marker.
  Future<void> clearGuestUserId() => _deleteMarkers(_guestPrefix);

  /// Marker row name for "the first full pull of this partnership has
  /// finished"; the partnership id follows the prefix. Removed together with
  /// the rest of the sync state when the partnership data is cleared.
  static const String _initialPullPrefix = '_initial_pull:';

  /// Records that a full [SyncEngine.pullAll] for [partnershipId] completed.
  /// Idempotent.
  Future<void> markInitialPullDone(String partnershipId) {
    return into(syncState).insert(
      SyncStateCompanion.insert(
        targetTable: '$_initialPullPrefix$partnershipId',
        lastPulledAt: Value(DateTime.now()),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Forgets that [partnershipId] was ever pulled.
  Future<void> clearInitialPull(String partnershipId) async {
    await (delete(syncState)..where(
          (t) => t.targetTable.equals('$_initialPullPrefix$partnershipId'),
        ))
        .go();
  }

  /// Whether a full pull of [partnershipId] has completed since the local
  /// data was last cleared. Emits again when that changes.
  Stream<bool> watchInitialPullDone(String partnershipId) {
    return (select(syncState)..where(
          (t) => t.targetTable.equals('$_initialPullPrefix$partnershipId'),
        ))
        .watch()
        .map((rows) => rows.isNotEmpty);
  }
}
