import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/events/app_event_bus.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/lists/data/repositories/drift_lists_repository.dart';
import 'package:twogether_app/features/lists/domain/events/item_purchased.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late AppEventBus bus;
  late DriftListsRepository repository;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    bus = AppEventBus();
    repository = DriftListsRepository(db, current, FixedClock(now), bus);
  });

  tearDown(() async {
    await db.close();
  });

  group('lists', () {
    test('createList assigns increasing positions; watchLists is ordered '
        'with zero counts for empty lists', () async {
      await repository.createList(name: 'Groceries', type: ListType.simple);
      await repository.createList(name: 'Renovation', type: ListType.complex);

      final lists = await repository.watchLists().first;

      expect(lists.map((l) => l.name).toList(), ['Groceries', 'Renovation']);
      expect(lists.map((l) => l.position).toList(), [0, 1]);
      expect(lists.every((l) => l.openCount == 0 && l.totalCount == 0), isTrue);
      expect(lists[1].type, ListType.complex);
      expect(lists.every((l) => l.createdBy == 'u1'), isTrue);
    });

    test('renameList overwrites name and icon', () async {
      final list = await repository.createList(
        name: 'Groceries',
        icon: '🛒',
        type: ListType.simple,
      );

      await repository.renameList(list.id, name: 'Shopping', icon: null);

      final updated = await repository.watchList(list.id).first;
      expect(updated?.name, 'Shopping');
      expect(updated?.icon, isNull);
    });

    test('reorderLists reassigns positions', () async {
      final a = await repository.createList(name: 'a', type: ListType.simple);
      final b = await repository.createList(name: 'b', type: ListType.simple);
      final c = await repository.createList(name: 'c', type: ListType.simple);

      await repository.reorderLists([c.id, a.id, b.id]);

      final lists = await repository.watchLists().first;
      final positionById = {for (final l in lists) l.id: l.position};
      expect(positionById, {c.id: 0, a.id: 1, b.id: 2});
    });

    test('deleteList hides the list from watchLists and watchList', () async {
      final list = await repository.createList(
        name: 'Groceries',
        type: ListType.simple,
      );

      await repository.deleteList(list.id);

      expect(await repository.watchLists().first, isEmpty);
      expect(await repository.watchList(list.id).first, isNull);
    });
  });

  group('items', () {
    test('addItem assigns increasing positions; checking one item updates '
        'counts and ordering', () async {
      final list = await repository.createList(
        name: 'Groceries',
        type: ListType.simple,
      );
      final a = await repository.addItem(list.id, 'Milk');
      final b = await repository.addItem(list.id, 'Eggs');
      final c = await repository.addItem(list.id, 'Bread');
      expect([a.position, b.position, c.position], [0, 1, 2]);

      await repository.setChecked(b.id, true);

      final items = await repository.watchItems(list.id).first;
      expect(items.map((i) => i.id).toList(), [a.id, c.id, b.id]);
      expect(items.firstWhere((i) => i.id == b.id).isChecked, isTrue);
      // Drift returns DateTime columns in local time; compare by instant.
      expect(items.firstWhere((i) => i.id == b.id).checkedAt?.toUtc(), now);

      final lists = await repository.watchLists().first;
      final groceries = lists.firstWhere((l) => l.id == list.id);
      expect(groceries.openCount, 2);
      expect(groceries.totalCount, 3);
    });

    test('deleteItem soft-deletes it out of watchItems', () async {
      final list = await repository.createList(
        name: 'Groceries',
        type: ListType.simple,
      );
      final item = await repository.addItem(list.id, 'Milk');

      await repository.deleteItem(item.id);

      expect(await repository.watchItems(list.id).first, isEmpty);
    });

    test(
      'watchItem streams the item by id and null once soft-deleted',
      () async {
        final list = await repository.createList(
          name: 'Groceries',
          type: ListType.simple,
        );
        final item = await repository.addItem(list.id, 'Milk');

        final watched = await repository.watchItem(item.id).first;
        expect(watched?.id, item.id);
        expect(watched?.text, 'Milk');

        await repository.deleteItem(item.id);

        expect(await repository.watchItem(item.id).first, isNull);
      },
    );

    test('reorderItems reassigns positions', () async {
      final list = await repository.createList(
        name: 'Groceries',
        type: ListType.simple,
      );
      final a = await repository.addItem(list.id, 'a');
      final b = await repository.addItem(list.id, 'b');
      final c = await repository.addItem(list.id, 'c');

      await repository.reorderItems(list.id, [c.id, a.id, b.id]);

      final items = await repository.watchItems(list.id).first;
      final positionById = {for (final i in items) i.id: i.position};
      expect(positionById, {c.id: 0, a.id: 1, b.id: 2});
    });

    test(
      'updateItem sets fields and clearDueDate clears the due date',
      () async {
        final list = await repository.createList(
          name: 'Renovation',
          type: ListType.complex,
        );
        final item = await repository.addItem(list.id, 'Paint');
        final due = DateTime.utc(2026, 2, 1);

        await repository.updateItem(
          item.id,
          description: 'Two coats',
          dueDate: due,
          estimatedCost: 5000,
          assignedTo: 'u2',
        );
        var updated = (await repository.watchItems(list.id).first).single;
        expect(updated.description, 'Two coats');
        // Drift returns DateTime columns in local time; compare by instant.
        expect(updated.dueDate?.toUtc(), due);
        expect(updated.estimatedCost, 5000);
        expect(updated.assignedTo, 'u2');

        await repository.updateItem(item.id, clearDueDate: true);
        updated = (await repository.watchItems(list.id).first).single;
        expect(updated.dueDate, isNull);
        // Unrelated fields are left untouched.
        expect(updated.description, 'Two coats');
        expect(updated.estimatedCost, 5000);
      },
    );
  });

  group('markPurchased', () {
    test('with a cost sets isPurchased, checks the item, and emits '
        'ItemPurchased', () async {
      final list = await repository.createList(
        name: 'Renovation',
        type: ListType.complex,
      );
      final item = await repository.addItem(list.id, 'Sofa');
      await repository.updateItem(item.id, estimatedCost: 12000);

      final events = <ItemPurchased>[];
      final sub = bus.on<ItemPurchased>().listen(events.add);
      addTearDown(sub.cancel);

      await repository.markPurchased(item.id, purchased: true);
      await Future<void>.delayed(Duration.zero);

      final updated = (await repository.watchItems(list.id).first).single;
      expect(updated.isPurchased, isTrue);
      expect(updated.isChecked, isTrue);
      expect(events, hasLength(1));
      expect(events.single.itemId, item.id);
      expect(events.single.listId, list.id);
      expect(events.single.listName, 'Renovation');
      expect(events.single.text, 'Sofa');
      expect(events.single.estimatedCost, 12000);
    });

    test('without a cost still sets isPurchased but emits nothing', () async {
      final list = await repository.createList(
        name: 'Renovation',
        type: ListType.complex,
      );
      final item = await repository.addItem(list.id, 'Rug');

      final events = <ItemPurchased>[];
      final sub = bus.on<ItemPurchased>().listen(events.add);
      addTearDown(sub.cancel);

      await repository.markPurchased(item.id, purchased: true);
      await Future<void>.delayed(Duration.zero);

      final updated = (await repository.watchItems(list.id).first).single;
      expect(updated.isPurchased, isTrue);
      expect(events, isEmpty);
    });
  });

  group('outbox', () {
    test('every mutating call enqueues an outbox row', () async {
      final list = await repository.createList(
        name: 'Groceries',
        type: ListType.simple,
      );
      final item = await repository.addItem(list.id, 'Milk');
      await repository.renameList(list.id, name: 'Shopping');
      await repository.setChecked(item.id, true);
      await repository.updateItem(item.id, text: 'Oat milk');
      await repository.markPurchased(item.id, purchased: true);
      await repository.deleteItem(item.id);
      await repository.deleteList(list.id);

      final pending = await db.outboxDao.pending(limit: 100);
      final listRows = pending.where((r) => r.targetTable == 'lists');
      final itemRows = pending.where((r) => r.targetTable == 'list_items');
      // create, rename, delete = 3 list rows.
      expect(listRows, hasLength(3));
      // add, setChecked, updateItem, markPurchased, delete = 5 item rows.
      expect(itemRows, hasLength(5));
    });
  });
}
