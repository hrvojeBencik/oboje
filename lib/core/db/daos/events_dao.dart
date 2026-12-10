import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/events.dart';

part 'events_dao.g.dart';

/// Reads and writes [Events]. Every write also enqueues an outbox row for
/// the sync engine; [applyRemoteEvent] applies incoming remote changes
/// with last-write-wins semantics and never enqueues.
@DriftAccessor(tables: [Events])
class EventsDao extends DatabaseAccessor<AppDatabase> with _$EventsDaoMixin {
  EventsDao(super.db);

  /// Events for [partnershipId] starting or still running at or after [from],
  /// soonest first, excluding soft-deleted.
  Stream<List<EventRow>> watchUpcoming(String partnershipId, DateTime from) {
    return (select(events)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.deletedAt.isNull() &
                (t.startsAt.isBiggerOrEqualValue(from) |
                    t.endsAt.isBiggerOrEqualValue(from) |
                    t.repeatRule.equalsValue(RepeatRule.never).not()),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]))
        .watch();
  }

  /// Events created by [userId] in [partnershipId] since [since], newest
  /// first, capped at [limit] in SQL, excluding soft-deleted. Feeds Home's
  /// "Recent activity".
  Stream<List<EventRow>> watchCreatedBy(
    String partnershipId,
    String userId,
    DateTime since, {
    required int limit,
  }) {
    return (select(events)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.createdBy.equals(userId) &
                t.createdAt.isBiggerOrEqualValue(since) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  /// Every live event for [partnershipId], soonest start first.
  Stream<List<EventRow>> watchAll(String partnershipId) {
    return (select(events)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]))
        .watch();
  }

  /// Pinned events for [partnershipId], soonest first, excluding
  /// soft-deleted.
  Stream<List<EventRow>> watchPinned(String partnershipId) {
    return (select(events)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.deletedAt.isNull() &
                t.isPinned.equals(true),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]))
        .watch();
  }

  /// Events for [partnershipId] starting before [before], most recent
  /// first, excluding soft-deleted, capped at [limit].
  Stream<List<EventRow>> watchPast(
    String partnershipId,
    DateTime before, {
    int limit = 20,
  }) {
    return (select(events)
          ..where(
            (t) =>
                t.partnershipId.equals(partnershipId) &
                t.deletedAt.isNull() &
                t.startsAt.isSmallerThanValue(before),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startsAt)])
          ..limit(limit))
        .watch();
  }

  /// The event with [id], live, or `null` once it doesn't exist or is
  /// soft-deleted.
  Stream<EventRow?> watchEvent(String id) {
    return (select(events)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  /// The event with [id], or `null` if it doesn't exist or is
  /// soft-deleted. One-shot (not live).
  Future<EventRow?> getEvent(String id) {
    return (select(
      events,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertEvent(EventsCompanion c) async {
    await transaction(() async {
      final before = await (select(
        events,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(events).insertOnConflictUpdate(c);
      final row = await (select(
        events,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'events',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the event with [id] and enqueues the deletion.
  Future<void> softDeleteEvent(String id, DateTime now) async {
    await transaction(() async {
      await (update(events)..where((t) => t.id.equals(id))).write(
        EventsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'events',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Applies an incoming remote event with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteEvent(EventRow row, {bool force = false}) async {
    final existing = await (select(
      events,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(events).insertOnConflictUpdate(row);
  }
}
