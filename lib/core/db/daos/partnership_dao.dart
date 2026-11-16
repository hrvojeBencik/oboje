import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/partnerships.dart';
import '../tables/profiles.dart';

part 'partnership_dao.g.dart';

/// Reads and writes [Partnerships] and [Profiles]. Every write also
/// enqueues an outbox row for the sync engine; `applyRemote*` methods apply
/// incoming remote changes and never enqueue. [applyRemote] uses
/// last-write-wins semantics; [applyRemoteProfile] is a plain upsert since
/// profiles have no `updated_at`-based LWW requirement.
@DriftAccessor(tables: [Partnerships, Profiles])
class PartnershipDao extends DatabaseAccessor<AppDatabase>
    with _$PartnershipDaoMixin {
  PartnershipDao(super.db);

  /// [userId]'s current (pending or active) partnership, live — the
  /// newest by `createdAt`, same pick `SupabasePartnershipRepository
  /// .watchCurrent`'s `_pickCurrent` makes remotely. Archived partnerships
  /// never count as "current". Used by `SessionCubit` to derive its
  /// landing state from Drift alone, before any remote read answers.
  Stream<PartnershipRow?> watchActiveForUser(String userId) {
    final query = select(partnerships)
      ..where(
        (t) =>
            (t.status.equalsValue(PartnershipStatus.active) |
                t.status.equalsValue(PartnershipStatus.pending)) &
            (t.user1Id.equals(userId) | t.user2Id.equals(userId)),
      )
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ])
      ..limit(1);
    return query.watchSingleOrNull();
  }

  /// Whether [userId] has an `archived` partnership row locally — shown
  /// as a caption on the Pairing screen (`PairingCubit.hasArchived`) so a
  /// re-pairing user knows their previous partnership's data is still
  /// around, just read-only until they pair again.
  Future<bool> hasArchivedForUser(String userId) async {
    final query = select(partnerships)
      ..where(
        (t) =>
            t.status.equalsValue(PartnershipStatus.archived) &
            (t.user1Id.equals(userId) | t.user2Id.equals(userId)),
      )
      ..limit(1);
    return (await query.get()).isNotEmpty;
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsert(PartnershipsCompanion c) async {
    await transaction(() async {
      final before = await (select(
        partnerships,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(partnerships).insertOnConflictUpdate(c);
      final row = await (select(
        partnerships,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'partnerships',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Applies an incoming remote partnership with last-write-wins
  /// semantics. Never enqueues.
  Future<void> applyRemote(PartnershipRow row, {bool force = false}) async {
    final existing = await (select(
      partnerships,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(partnerships).insertOnConflictUpdate(row);
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  ///
  /// Not called anywhere in production: `profiles` is not in
  /// `SyncEngine.syncedTables`, so a row enqueued here would sit in the
  /// outbox forever, retried on every drain, blocking real rows behind it
  /// (this is exactly how stale `profiles` rows ended up stuck at the
  /// head of devices' outboxes). `SupabaseProfileRepository.updateDisplayName`
  /// writes to Supabase directly and mirrors the result locally via
  /// [applyRemoteProfile], which never enqueues — that is the only path
  /// that should ever touch this table locally. Kept (rather than
  /// deleted) only for the enqueue-semantics regression test in
  /// `partnership_dao_test.dart`; do not call this from new code.
  Future<void> upsertProfile(ProfilesCompanion c) async {
    await transaction(() async {
      await into(profiles).insertOnConflictUpdate(c);
      final row = await (select(
        profiles,
      )..where((t) => t.userId.equals(c.userId.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'profiles',
        rowId: row.userId,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// The profile row for [userId], if any.
  Future<ProfileRow?> getProfile(String userId) {
    return (select(
      profiles,
    )..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  /// The profile row for [userId], live, or `null` if it has not been
  /// mirrored yet.
  Stream<ProfileRow?> watchProfile(String userId) {
    return (select(
      profiles,
    )..where((t) => t.userId.equals(userId))).watchSingleOrNull();
  }

  /// Mirrors an incoming remote profile row. Profiles have no
  /// `updated_at`-based LWW requirement, so this is a plain upsert. Never
  /// enqueues.
  Future<void> applyRemoteProfile(ProfileRow row) async {
    await into(profiles).insertOnConflictUpdate(row);
  }
}
