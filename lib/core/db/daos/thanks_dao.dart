import 'package:drift/drift.dart';

import '../app_database.dart';
import '../remote_json.dart';
import '../tables/thanks.dart';

part 'thanks_dao.g.dart';

/// Reads and writes [Thanks]. [insertThanks] also enqueues an outbox row for
/// the sync engine; [applyRemoteThanks] applies incoming remote changes with
/// last-write-wins semantics and never enqueues.
@DriftAccessor(tables: [Thanks])
class ThanksDao extends DatabaseAccessor<AppDatabase> with _$ThanksDaoMixin {
  ThanksDao(super.db);

  /// Live thank-yous [userId] sent in [partnershipId], newest first.
  Stream<List<ThanksRow>> watchSentBy(String partnershipId, String userId) {
    return (select(thanks)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.createdBy.equals(userId) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Live thank-yous sent to [userId] since [since], newest first, capped at
  /// [limit]. Feeds Home's "Ana thanked you for Groceries".
  Stream<List<ThanksRow>> watchReceived(
    String partnershipId,
    String userId,
    DateTime since, {
    required int limit,
  }) {
    return (select(thanks)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.toUser.equals(userId) &
                t.createdAt.isBiggerOrEqualValue(since) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  /// Live thank-yous (either direction) created in `[from, to)`, one-shot.
  Future<List<ThanksRow>> thanksBetween(
    String partnershipId,
    DateTime from,
    DateTime to,
  ) {
    return (select(thanks)..where(
          (t) =>
              t.partnershipId.equals(partnershipId) &
              t.deletedAt.isNull() &
              t.createdAt.isBiggerOrEqualValue(from) &
              t.createdAt.isSmallerThanValue(to),
        ))
        .get();
  }

  /// Whether [userId] already thanked for the target.
  Future<bool> hasThanked(String userId, String targetKind, String targetId) {
    return (select(thanks)..where(
          (t) =>
              t.createdBy.equals(userId) &
              t.targetKind.equals(targetKind) &
              t.targetId.equals(targetId) &
              t.deletedAt.isNull(),
        ))
        .get()
        .then((List<ThanksRow> rows) => rows.isNotEmpty);
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> insertThanks(ThanksCompanion c) async {
    await transaction(() async {
      await into(thanks).insertOnConflictUpdate(c);
      final ThanksRow row = await (select(
        thanks,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'thanks',
        rowId: row.id,
        before: null,
        after: row.toRemoteJson(),
      );
    });
  }

  /// Applies an incoming remote thank-you with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteThanks(ThanksRow row, {bool force = false}) async {
    final ThanksRow? existing = await (select(
      thanks,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(thanks).insertOnConflictUpdate(row);
  }
}
