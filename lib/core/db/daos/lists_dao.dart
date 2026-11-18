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

  /// One-shot lookup of the list with [id], or `null` if it doesn't exist or
  /// is soft-deleted. Prefer this over `watchList(id).first` for a single
  /// read: subscribing to and immediately cancelling a `.watch()` stream
  /// schedules drift's own cleanup `Timer` (see `StreamQueryStore
  /// .markAsClosed`), which real Flutter widget tests can trip over.
  Future<ListRow?> getList(String id) {
    return (select(
      lists,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// One-shot lookup of every list within [partnershipId], excluding
  /// soft-deleted ones. See [getList] for why this is preferred over
  /// `watchLists(partnershipId).first` for a single read.
  Future<List<ListRow>> getLists(String partnershipId) {
    return (select(lists)..where(
          (t) => t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
        ))
        .get();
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

  /// Items created by [userId] in [partnershipId] since [since], newest
  /// first, capped at [limit] in SQL, each paired with its list's name.
  /// Excludes soft-deleted items and items of soft-deleted lists. Feeds
  /// Home's "Recent activity".
  Stream<List<({ListItemRow item, String listName})>> watchItemsCreatedBy(
    String partnershipId,
    String userId,
    DateTime since, {
    required int limit,
  }) {
    final query =
        select(listItems)
            .join([innerJoin(lists, lists.id.equalsExp(listItems.listId))])
          ..where(
            listItems.partnershipId.equals(partnershipId) &
                listItems.createdBy.equals(userId) &
                listItems.createdAt.isBiggerOrEqualValue(since) &
                listItems.deletedAt.isNull() &
                lists.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(listItems.createdAt)])
          ..limit(limit);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (item: row.readTable(listItems), listName: row.read(lists.name)!),
      ],
    );
  }

  /// Items ticked by [userId] at or after [since], newest check-off first,
  /// at most [limit]. Items that are unchecked again (`checked_by` is
  /// cleared), soft-deleted items and items of deleted lists are excluded.
  Stream<List<({ListItemRow item, String listName})>> watchItemsCheckedBy(
    String partnershipId,
    String userId,
    DateTime since, {
    required int limit,
  }) {
    final query =
        select(listItems)
            .join([innerJoin(lists, lists.id.equalsExp(listItems.listId))])
          ..where(
            listItems.partnershipId.equals(partnershipId) &
                listItems.isChecked.equals(true) &
                listItems.checkedBy.equals(userId) &
                listItems.checkedAt.isBiggerOrEqualValue(since) &
                listItems.deletedAt.isNull() &
                lists.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(listItems.checkedAt)])
          ..limit(limit);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (item: row.readTable(listItems), listName: row.read(lists.name)!),
      ],
    );
  }

  /// Items created in [partnershipId] since [since], newest first, capped
  /// at [limit] in SQL. Deliberately includes checked and soft-deleted
  /// items: it is the couple's history, used to suggest item texts.
  /// Each row carries the type of its list (null when the list row is
  /// unknown locally), so suggestions can favour lists like the current one.
  Future<List<({ListItemRow item, ListType? listType})>> getItemHistory(
    String partnershipId,
    DateTime since, {
    required int limit,
  }) async {
    final query =
        select(listItems)
            .join([leftOuterJoin(lists, lists.id.equalsExp(listItems.listId))])
          ..where(
            listItems.partnershipId.equals(partnershipId) &
                listItems.createdAt.isBiggerOrEqualValue(since),
          )
          ..orderBy([OrderingTerm.desc(listItems.createdAt)])
          ..limit(limit);
    final rows = await query.get();
    return [
      for (final row in rows)
        (
          item: row.readTable(listItems),
          listType: row.readTableOrNull(lists)?.type,
        ),
    ];
  }

  /// The item with [id], or `null` if it doesn't exist or is soft-deleted.
  Future<ListItemRow?> getItem(String id) {
    return (select(
      listItems,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// The item with [id], live, or `null` if it doesn't exist or is
  /// soft-deleted.
  Stream<ListItemRow?> watchItem(String id) {
    return (select(listItems)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  /// One-shot lookup of every item within [listId], excluding soft-deleted
  /// ones. See [getList] for why this is preferred over
  /// `watchItems(listId).first` for a single read.
  Future<List<ListItemRow>> getItems(String listId) {
    return (select(
      listItems,
    )..where((t) => t.listId.equals(listId) & t.deletedAt.isNull())).get();
  }

  /// Item counts and Σ `estimatedCost` per list within [partnershipId],
  /// live, excluding soft-deleted items: `open` is the unchecked-item
  /// count, `total` is every item, `estimated` sums `estimatedCost` across
  /// unchecked items only, `planned` sums it across every item and `spent`
  /// across checked items. A list with no items has no entry in the
  /// returned map.
  Stream<
    Map<String, ({int open, int total, int estimated, int planned, int spent})>
  >
  watchCounts(String partnershipId) {
    final total = countAll();
    final open = countAll(filter: listItems.isChecked.equals(false));
    final estimated = coalesce([
      listItems.estimatedCost.sum(filter: listItems.isChecked.equals(false)),
      const Constant(0),
    ]);

    final planned = coalesce([
      listItems.estimatedCost.sum(),
      const Constant(0),
    ]);
    final spent = coalesce([
      listItems.estimatedCost.sum(filter: listItems.isChecked.equals(true)),
      const Constant(0),
    ]);

    final query = selectOnly(listItems)
      ..addColumns([listItems.listId, total, open, estimated, planned, spent])
      ..where(
        listItems.partnershipId.equals(partnershipId) &
            listItems.deletedAt.isNull(),
      )
      ..groupBy([listItems.listId]);

    return query.watch().map(
      (rows) => {
        for (final row in rows)
          row.read(listItems.listId)!: (
            open: row.read(open) ?? 0,
            total: row.read(total) ?? 0,
            estimated: row.read(estimated) ?? 0,
            planned: row.read(planned) ?? 0,
            spent: row.read(spent) ?? 0,
          ),
      },
    );
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertList(ListsCompanion c) async {
    await transaction(() async {
      final before = await (select(
        lists,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(lists).insertOnConflictUpdate(c);
      final row = await (select(
        lists,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'lists',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> upsertItem(ListItemsCompanion c) async {
    await transaction(() async {
      final before = await (select(
        listItems,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(listItems).insertOnConflictUpdate(c);
      final row = await (select(
        listItems,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'list_items',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Soft-deletes the list with [id] and enqueues the deletion.
  Future<void> softDeleteList(String id, DateTime now) async {
    await transaction(() async {
      final items = await getItems(id);
      for (final item in items) {
        await db.attachmentsDao.softDeleteForParent(
          AttachmentParent.listItem,
          item.id,
          now,
        );
      }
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
      await db.attachmentsDao.softDeleteForParent(
        AttachmentParent.listItem,
        id,
        now,
      );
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
      final beforeById = {
        for (final row in current) row.id: row.toRemoteJson(),
      };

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
        await db.outboxDao.enqueueWrite(
          tableName: 'lists',
          rowId: row.id,
          before: beforeById[id],
          after: row.toRemoteJson(),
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
      final beforeById = {
        for (final row in current) row.id: row.toRemoteJson(),
      };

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
        await db.outboxDao.enqueueWrite(
          tableName: 'list_items',
          rowId: row.id,
          before: beforeById[id],
          after: row.toRemoteJson(),
        );
      }
    });
  }

  /// Sets `linkedTransactionId` on the item with [id] and enqueues the
  /// upsert.
  Future<void> linkTransaction(
    String id,
    String transactionId,
    DateTime now,
  ) async {
    await transaction(() async {
      final before = await (select(
        listItems,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      await (update(listItems)..where((t) => t.id.equals(id))).write(
        ListItemsCompanion(
          linkedTransactionId: Value(transactionId),
          updatedAt: Value(now),
        ),
      );
      final row = await (select(
        listItems,
      )..where((t) => t.id.equals(id))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'list_items',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Applies an incoming remote list with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteList(ListRow row, {bool force = false}) async {
    final existing = await (select(
      lists,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(lists).insertOnConflictUpdate(row);
  }

  /// Applies an incoming remote item with last-write-wins semantics.
  /// Never enqueues.
  Future<void> applyRemoteItem(ListItemRow row, {bool force = false}) async {
    final existing = await (select(
      listItems,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(listItems).insertOnConflictUpdate(row);
  }
}
