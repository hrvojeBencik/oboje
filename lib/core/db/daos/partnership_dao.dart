import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/partnerships.dart';
import '../tables/profiles.dart';

part 'partnership_dao.g.dart';

/// Reads and writes [Partnerships] and [Profiles]. Every write also
/// enqueues an outbox row for the sync engine; [applyRemote] applies
/// incoming remote changes with last-write-wins semantics and never
/// enqueues.
@DriftAccessor(tables: [Partnerships, Profiles])
class PartnershipDao extends DatabaseAccessor<AppDatabase>
    with _$PartnershipDaoMixin {
  PartnershipDao(super.db);

  /// The active partnership [userId] belongs to, if any.
  Stream<PartnershipRow?> watchActive(String userId) {
    return (select(partnerships)..where(
          (t) =>
              t.status.equalsValue(PartnershipStatus.active) &
              (t.user1Id.equals(userId) | t.user2Id.equals(userId)),
        ))
        .watchSingleOrNull();
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsert(PartnershipsCompanion c) async {
    await transaction(() async {
      await into(partnerships).insertOnConflictUpdate(c);
      final row = await (select(
        partnerships,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'partnerships',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Applies an incoming remote partnership with last-write-wins
  /// semantics. Never enqueues.
  Future<void> applyRemote(PartnershipRow row) async {
    final existing = await (select(
      partnerships,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(partnerships).insertOnConflictUpdate(row);
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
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
}
