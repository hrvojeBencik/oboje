import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/list_items.dart';
import '../tables/lists.dart';

part 'lists_dao.g.dart';

/// Reads and writes [Lists] and [ListItems]. Every write also enqueues an
/// outbox row for the sync engine; `applyRemote*` methods apply incoming
/// remote changes with last-write-wins semantics and never enqueue.
@DriftAccessor(tables: [Lists, ListItems])
class ListsDao extends DatabaseAccessor<AppDatabase> with _$ListsDaoMixin {
  ListsDao(super.db);

  /// Lists for [partnershipId], ordered by position, excluding soft-deleted.
  Stream<List<ListRow>> watchLists(String partnershipId) {
    return (select(lists)
          ..where(
            (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .watch();
  }

  /// The list with [id], live, or `null` if it doesn't exist or is
  /// soft-deleted.
  Stream<ListRow?> watchList(String id) {
    return (select(lists)..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  /// Items for [listId]: unchecked items ordered by position first, then
  /// checked items ordered by position; excludes soft-deleted.
  Stream<List<ListItemRow>> watchItems(String listId) {
    return (select(listItems)
          ..where((t) => t.listId.equals(listId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.isChecked),
            (t) => OrderingTerm.asc(t.position),
          ]))
        .watch();
  }

  /// The item with [id], or `null` if it doesn't exist or is soft-deleted.
  Future<ListItemRow?> getItem(String id) {
    return (select(
      listItems,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertList(ListsCompanion c) async {
    await transaction(() async {
      await into(lists).insertOnConflictUpdate(c);
      final row = await (select(
        lists,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'lists',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertItem(ListItemsCompanion c) async {
    await transaction(() async {
      await into(listItems).insertOnConflictUpdate(c);
      final row = await (select(
        listItems,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'list_items',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the list with [id] and enqueues the deletion.
  Future<void> softDeleteList(String id, DateTime now) async {
    await transaction(() async {
      await (update(lists)..where((t) => t.id.equals(id))).write(
        ListsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'lists',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Soft-deletes the item with [id] and enqueues the deletion.
  Future<void> softDeleteItem(String id, DateTime now) async {
    await transaction(() async {
      await (update(listItems)..where((t) => t.id.equals(id))).write(
        ListItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'list_items',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Reassigns positions 0..n for [orderedIds] within [partnershipId] and
  /// enqueues an upsert for each list whose position actually changed.
  /// Lists already at their target index are left untouched: no write, no
  /// outbox row.
  Future<void> reorderLists(
    String partnershipId,
    List<String> orderedIds,
    DateTime now,
  ) async {
    await transaction(() async {
      final current =
          await (select(lists)..where(
                (t) =>
                    t.id.isIn(orderedIds) &
                    t.partnershipId.equals(partnershipId),
              ))
              .get();
      final positionById = {for (final row in current) row.id: row.position};

      for (var i = 0; i < orderedIds.length; i++) {
        final id = orderedIds[i];
        if (positionById[id] == i) {
          continue;
        }
        await (update(lists)..where((t) => t.id.equals(id))).write(
          ListsCompanion(position: Value(i), updatedAt: Value(now)),
        );
        final row = await (select(
          lists,
        )..where((t) => t.id.equals(id))).getSingle();
        await db.outboxDao.enqueue(
          tableName: 'lists',
          rowId: row.id,
          op: OutboxOp.upsert,
          payload: row.toRemoteJson(),
        );
      }
    });
  }

  /// Reassigns positions 0..n for [orderedIds] and enqueues an upsert for
  /// each item whose position actually changed. Items already at their
  /// target index are left untouched: no write, no outbox row.
  Future<void> reorderItems(
    String listId,
    List<String> orderedIds,
    DateTime now,
  ) async {
    await transaction(() async {
      final current = await (select(
        listItems,
      )..where((t) => t.id.isIn(orderedIds))).get();
      final positionById = {for (final row in current) row.id: row.position};

      for (var i = 0; i < orderedIds.length; i++) {
        final id = orderedIds[i];
        if (positionById[id] == i) {
          continue;
        }
        await (update(listItems)..where((t) => t.id.equals(id))).write(
          ListItemsCompanion(position: Value(i), updatedAt: Value(now)),
        );
        final row = await (select(
          listItems,
        )..where((t) => t.id.equals(id))).getSingle();
        await db.outboxDao.enqueue(
          tableName: 'list_items',
          rowId: row.id,
          op: OutboxOp.upsert,
          payload: row.toRemoteJson(),
        );
      }
    });
  }

  /// Applies an incoming remote list with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteList(ListRow row) async {
    final existing = await (select(
      lists,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(lists).insertOnConflictUpdate(row);
  }

  /// Applies an incoming remote item with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteItem(ListItemRow row) async {
    final existing = await (select(
      listItems,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(listItems).insertOnConflictUpdate(row);
  }
}
