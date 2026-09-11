import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> clearOutbox() async {
    for (final row in await db.outboxDao.pending()) {
      await db.outboxDao.markDone(row.seq);
    }
  }

  Future<void> insertItem(
    String id, {
    required int position,
    required bool isChecked,
  }) {
    return db.listsDao.upsertItem(
      ListItemsCompanion.insert(
        id: id,
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        listId: 'l1',
        itemText: '$id text',
        position: position,
        isChecked: Value(isChecked),
      ),
    );
  }

  Future<void> insertList(String id, {required int position}) {
    return db.listsDao.upsertList(
      ListsCompanion.insert(
        id: id,
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        name: '$id name',
        type: ListType.simple,
        position: position,
      ),
    );
  }

  group('ListsDao lists', () {
    test('upsertList and softDeleteList update watchLists and enqueue both '
        'ops in order', () async {
      await db.listsDao.upsertList(
        ListsCompanion.insert(
          id: 'l1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          name: 'Groceries',
          type: ListType.simple,
          position: 0,
        ),
      );

      final afterInsert = await db.listsDao.watchLists('p1').first;
      expect(afterInsert, hasLength(1));
      expect(afterInsert.single.name, 'Groceries');

      await db.listsDao.softDeleteList('l1', now);

      final afterDelete = await db.listsDao.watchLists('p1').first;
      expect(afterDelete, isEmpty);

      final pending = await db.outboxDao.pending();
      expect(pending.map((e) => e.op).toList(), [
        OutboxOp.upsert,
        OutboxOp.delete,
      ]);
      expect(pending.map((e) => e.rowId).toList(), ['l1', 'l1']);
    });

    test('watchList streams the row by id and null once soft-deleted, but '
        'null before insertion', () async {
      expect(await db.listsDao.watchList('l1').first, isNull);

      await insertList('l1', position: 0);
      var row = await db.listsDao.watchList('l1').first;
      expect(row?.id, 'l1');
      expect(row?.name, 'l1 name');

      await db.listsDao.softDeleteList('l1', now);
      row = await db.listsDao.watchList('l1').first;
      expect(row, isNull);
    });

    test(
      'reorderLists reassigns positions 0..n and enqueues one row per id',
      () async {
        await insertList('a', position: 0);
        await insertList('b', position: 1);
        await insertList('c', position: 2);
        await clearOutbox();

        await db.listsDao.reorderLists('p1', ['c', 'a', 'b'], now);

        final lists = await db.listsDao.watchLists('p1').first;
        final positionById = {for (final list in lists) list.id: list.position};
        expect(positionById, {'c': 0, 'a': 1, 'b': 2});

        final pending = await db.outboxDao.pending();
        expect(pending, hasLength(3));
      },
    );

    test('reorderLists enqueues nothing when the order is unchanged', () async {
      await insertList('a', position: 0);
      await insertList('b', position: 1);
      await insertList('c', position: 2);
      await clearOutbox();

      await db.listsDao.reorderLists('p1', ['a', 'b', 'c'], now);

      final lists = await db.listsDao.watchLists('p1').first;
      final positionById = {for (final list in lists) list.id: list.position};
      expect(positionById, {'a': 0, 'b': 1, 'c': 2});

      expect(await db.outboxDao.pending(), isEmpty);
    });
  });

  group('ListsDao items', () {
    test('watchItems orders unchecked items by position first, then checked '
        'items by position', () async {
      await insertItem('a', position: 2, isChecked: false);
      await insertItem('b', position: 0, isChecked: true);
      await insertItem('c', position: 1, isChecked: false);

      final items = await db.listsDao.watchItems('l1').first;

      expect(items.map((e) => e.id).toList(), ['c', 'a', 'b']);
    });

    test('getItem returns the row by id, or null when missing or '
        'soft-deleted', () async {
      expect(await db.listsDao.getItem('a'), isNull);

      await insertItem('a', position: 0, isChecked: false);
      final row = await db.listsDao.getItem('a');
      expect(row?.id, 'a');
      expect(row?.itemText, 'a text');

      await db.listsDao.softDeleteItem('a', now);
      expect(await db.listsDao.getItem('a'), isNull);
    });

    test('watchItem streams the row by id and null once soft-deleted, but '
        'null before insertion', () async {
      expect(await db.listsDao.watchItem('a').first, isNull);

      await insertItem('a', position: 0, isChecked: false);
      var row = await db.listsDao.watchItem('a').first;
      expect(row?.id, 'a');
      expect(row?.itemText, 'a text');

      await db.listsDao.softDeleteItem('a', now);
      row = await db.listsDao.watchItem('a').first;
      expect(row, isNull);
    });

    test(
      'reorderItems reassigns positions 0..n and enqueues one row per id',
      () async {
        await insertItem('a', position: 0, isChecked: false);
        await insertItem('b', position: 1, isChecked: false);
        await insertItem('c', position: 2, isChecked: false);
        await clearOutbox();

        await db.listsDao.reorderItems('l1', ['c', 'a', 'b'], now);

        final items = await db.listsDao.watchItems('l1').first;
        final positionById = {for (final item in items) item.id: item.position};
        expect(positionById, {'c': 0, 'a': 1, 'b': 2});

        final pending = await db.outboxDao.pending();
        expect(pending, hasLength(3));
      },
    );

    test('reorderItems enqueues nothing when the order is unchanged', () async {
      await insertItem('a', position: 0, isChecked: false);
      await insertItem('b', position: 1, isChecked: false);
      await insertItem('c', position: 2, isChecked: false);
      await clearOutbox();

      await db.listsDao.reorderItems('l1', ['a', 'b', 'c'], now);

      final items = await db.listsDao.watchItems('l1').first;
      final positionById = {for (final item in items) item.id: item.position};
      expect(positionById, {'a': 0, 'b': 1, 'c': 2});

      expect(await db.outboxDao.pending(), isEmpty);
    });

    test(
      'reorderItems only enqueues rows whose position actually changed',
      () async {
        await insertItem('a', position: 0, isChecked: false);
        await insertItem('b', position: 1, isChecked: false);
        await insertItem('c', position: 2, isChecked: false);
        await clearOutbox();

        await db.listsDao.reorderItems('l1', ['c', 'a', 'b'], now);

        final pending = await db.outboxDao.pending();
        expect(pending, hasLength(3));
        expect(pending.map((e) => e.rowId).toSet(), {'a', 'b', 'c'});
      },
    );

    test('applyRemoteItem only overwrites with a strictly newer updatedAt '
        'and never enqueues', () async {
      await insertItem('a', position: 0, isChecked: false);
      await clearOutbox();

      final local = await (db.select(
        db.listItems,
      )..where((t) => t.id.equals('a'))).getSingle();

      final older = local.copyWith(
        itemText: 'stale',
        updatedAt: now.subtract(const Duration(days: 1)),
      );
      await db.listsDao.applyRemoteItem(older);

      var current = await (db.select(
        db.listItems,
      )..where((t) => t.id.equals('a'))).getSingle();
      expect(current.itemText, 'a text');

      final newer = local.copyWith(
        itemText: 'fresh',
        updatedAt: now.add(const Duration(days: 1)),
      );
      await db.listsDao.applyRemoteItem(newer);

      current = await (db.select(
        db.listItems,
      )..where((t) => t.id.equals('a'))).getSingle();
      expect(current.itemText, 'fresh');

      expect(await db.outboxDao.pending(), isEmpty);
    });
  });
}
