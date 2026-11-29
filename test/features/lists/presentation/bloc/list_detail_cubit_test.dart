import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/util/undo_snackbar.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/session/last_used_list.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/usecases/add_item_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/delete_item_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/delete_list_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/rename_list_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/reorder_items_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/set_checked_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_items_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/set_list_budget_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_list_use_case.dart';
import 'package:oboje_app/features/lists/presentation/bloc/list_detail_cubit.dart';
import 'package:oboje_app/features/lists/presentation/bloc/list_detail_state.dart';

class _MockWatchList extends Mock implements WatchListUseCase {}

class _MockWatchItems extends Mock implements WatchItemsUseCase {}

class _MockAddItem extends Mock implements AddItemUseCase {}

class _MockSetChecked extends Mock implements SetCheckedUseCase {}

class _MockDeleteItem extends Mock implements DeleteItemUseCase {}

class _MockReorderItems extends Mock implements ReorderItemsUseCase {}

class _MockRenameList extends Mock implements RenameListUseCase {}

class _MockDeleteList extends Mock implements DeleteListUseCase {}

class _MockSetBudget extends Mock implements SetListBudgetUseCase {}

ShoppingList _list({String id = 'l1', String name = 'Groceries'}) {
  return ShoppingList(
    id: id,
    name: name,
    type: ListType.simple,
    position: 0,
    createdBy: 'u1',
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

ListItem _item(
  String id, {
  String text = 'Olive oil',
  bool isChecked = false,
  int position = 0,
}) {
  return ListItem(
    id: id,
    listId: 'l1',
    text: text,
    isChecked: isChecked,
    position: position,
    createdBy: 'u1',
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late _MockWatchList watchList;
  late _MockWatchItems watchItems;
  late _MockAddItem addItem;
  late _MockSetChecked setChecked;
  late _MockDeleteItem deleteItem;
  late _MockReorderItems reorderItems;
  late _MockRenameList renameList;
  late _MockDeleteList deleteList;
  late _MockSetBudget setBudget;
  late AppDatabase db;
  late CurrentPartnership current;
  late LastUsedList lastUsedList;
  late StreamController<ShoppingList?> listController;
  late StreamController<List<ListItem>> itemsController;

  ListDetailCubit buildCubit() => ListDetailCubit(
    'l1',
    watchList,
    watchItems,
    addItem,
    setChecked,
    deleteItem,
    reorderItems,
    renameList,
    deleteList,
    db,
    current,
    lastUsedList,
    setBudget,
  );

  setUp(() {
    watchList = _MockWatchList();
    watchItems = _MockWatchItems();
    addItem = _MockAddItem();
    setChecked = _MockSetChecked();
    deleteItem = _MockDeleteItem();
    reorderItems = _MockReorderItems();
    renameList = _MockRenameList();
    deleteList = _MockDeleteList();
    setBudget = _MockSetBudget();
    db = AppDatabase(NativeDatabase.memory());
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    lastUsedList = LastUsedList();
    listController = StreamController<ShoppingList?>.broadcast();
    itemsController = StreamController<List<ListItem>>.broadcast();
    when(() => watchList('l1')).thenAnswer((_) => listController.stream);
    when(() => watchItems('l1')).thenAnswer((_) => itemsController.stream);
    when(() => addItem(any(), any())).thenAnswer((_) async => _item('i1'));
    when(() => setChecked(any(), any())).thenAnswer((_) async {});
    when(() => deleteItem(any())).thenAnswer((_) async {});
    when(() => reorderItems(any(), any())).thenAnswer((_) async {});
    when(
      () => renameList(
        any(),
        name: any(named: 'name'),
        icon: any(named: 'icon'),
      ),
    ).thenAnswer((_) async {});
    when(() => deleteList('l1')).thenAnswer((_) async {});
    ListDetailCubit.undoDelay = const Duration(milliseconds: 20);
  });

  tearDown(() async {
    ListDetailCubit.undoDelay = kUndoDelay;
    await listController.close();
    await itemsController.close();
    await db.close();
  });

  group('ListDetailCubit', () {
    blocTest<ListDetailCubit, ListDetailState>(
      'start emits loaded once both the list and items streams deliver',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        listController.add(_list());
        itemsController.add([_item('i1')]);
      },
      expect: () => [
        ListDetailState.loaded(_list(), [_item('i1')]),
      ],
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'start emits missing when the list stream delivers null',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        itemsController.add(const <ListItem>[]);
        listController.add(null);
      },
      expect: () => const [ListDetailState.missing()],
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'addItem trims the text, delegates to AddItemUseCase and remembers '
      'this list as last-used',
      build: buildCubit,
      act: (cubit) => cubit.addItem('  Bread  '),
      verify: (_) {
        verify(() => addItem('l1', 'Bread')).called(1);
        expect(lastUsedList.listId, 'l1');
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'addItem does nothing for blank text',
      build: buildCubit,
      act: (cubit) => cubit.addItem('   '),
      verify: (_) {
        verifyNever(() => addItem(any(), any()));
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'toggle delegates to SetCheckedUseCase with the flipped value',
      build: buildCubit,
      act: (cubit) => cubit.toggle(_item('i1')),
      verify: (_) {
        verify(() => setChecked('i1', true)).called(1);
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'deleteItem removes the item from view, keeps it as pendingDelete, '
      'and commits the repository delete after undoDelay',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        listController.add(_list());
        itemsController.add([_item('i1'), _item('i2', text: 'Lemons')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteItem('i1');
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      expect: () => [
        ListDetailState.loaded(_list(), [
          _item('i1'),
          _item('i2', text: 'Lemons'),
        ]),
        ListDetailState.loaded(_list(), [
          _item('i2', text: 'Lemons'),
        ], pendingDelete: _item('i1')),
      ],
      verify: (_) {
        verify(() => deleteItem('i1')).called(1);
      },
    );

    test('a pending delete also leaves the open and total counts', () async {
      ListDetailCubit.undoDelay = const Duration(seconds: 30);
      final ListDetailCubit cubit = buildCubit()..start();
      addTearDown(cubit.close);
      final ShoppingList counted = _list().copyWith(
        openCount: 1,
        totalCount: 2,
      );
      listController.add(counted);
      itemsController.add([_item('i1'), _item('i2', isChecked: true)]);
      await Future<void>.delayed(Duration.zero);

      cubit.deleteItem('i1');
      ShoppingList shown() => (cubit.state as ListDetailLoaded).list;
      expect((shown().openCount, shown().totalCount), (0, 1));

      cubit.undoDelete();
      expect((shown().openCount, shown().totalCount), (1, 2));

      cubit.deleteItem('i2');
      expect((shown().openCount, shown().totalCount), (1, 1));
    });

    test('a delete committed by the next swipe stays hidden until the '
        'stream drops it', () async {
      ListDetailCubit.undoDelay = const Duration(seconds: 30);
      final ListDetailCubit cubit = buildCubit()..start();
      addTearDown(cubit.close);
      listController.add(_list().copyWith(openCount: 2, totalCount: 2));
      itemsController.add([_item('i1'), _item('i2')]);
      await Future<void>.delayed(Duration.zero);

      cubit.deleteItem('i1');
      cubit.deleteItem('i2');
      final ListDetailLoaded loaded = cubit.state as ListDetailLoaded;
      expect(loaded.items, isEmpty);
      expect(loaded.list.totalCount, 0);

      itemsController.add([_item('i2')]);
      await Future<void>.delayed(Duration.zero);
      expect((cubit.state as ListDetailLoaded).items, isEmpty);
    });

    blocTest<ListDetailCubit, ListDetailState>(
      'undoDelete cancels the pending delete before undoDelay elapses',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        listController.add(_list());
        itemsController.add([_item('i1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteItem('i1');
        cubit.undoDelete();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      expect: () => [
        ListDetailState.loaded(_list(), [_item('i1')]),
        ListDetailState.loaded(
          _list(),
          const <ListItem>[],
          pendingDelete: _item('i1'),
        ),
        ListDetailState.loaded(_list(), [_item('i1')]),
      ],
      verify: (_) {
        verifyNever(() => deleteItem(any()));
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'clearChecked removes only ticked items behind one undo window and '
      'commits each delete after undoDelay',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        listController.add(_list());
        itemsController.add([
          _item('i1', isChecked: true),
          _item('i2', text: 'Lemons'),
          _item('i3', text: 'Milk', isChecked: true),
        ]);
        await Future<void>.delayed(Duration.zero);
        cubit.clearChecked();
        expect(cubit.pendingDeleteCount, 2);
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      skip: 1,
      expect: () => [
        ListDetailState.loaded(_list(), [
          _item('i2', text: 'Lemons'),
        ], pendingDelete: _item('i1', isChecked: true)),
      ],
      verify: (_) {
        verify(() => deleteItem('i1')).called(1);
        verify(() => deleteItem('i3')).called(1);
        verifyNever(() => deleteItem('i2'));
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'undoDelete after clearChecked restores every ticked item',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        listController.add(_list());
        itemsController.add([
          _item('i1', isChecked: true),
          _item('i2', text: 'Lemons', isChecked: true),
        ]);
        await Future<void>.delayed(Duration.zero);
        cubit.clearChecked();
        cubit.undoDelete();
        await Future<void>.delayed(const Duration(milliseconds: 60));
        expect(cubit.pendingDeleteCount, 0);
      },
      verify: (_) {
        verifyNever(() => deleteItem(any()));
      },
    );

    test(
      'close() flushes a still-pending delete instead of dropping it',
      () async {
        ListDetailCubit.undoDelay = const Duration(seconds: 30);
        final cubit = buildCubit();
        cubit.start();
        listController.add(_list());
        itemsController.add([_item('i1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteItem('i1');

        await cubit.close();

        verify(() => deleteItem('i1')).called(1);
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'reorder maps visible indices to ids among unchecked items only, '
      'skipping checked items entirely',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        listController.add(_list());
        itemsController.add([
          _item('i1', text: 'A'),
          _item('i2', text: 'B'),
          _item('i3', text: 'C'),
          _item('i4', text: 'Done', isChecked: true),
        ]);
        await Future<void>.delayed(Duration.zero);
        await cubit.reorder(0, 2);
      },
      verify: (_) {
        verify(() => reorderItems('l1', ['i2', 'i3', 'i1'])).called(1);
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'rename trims the name and delegates to RenameListUseCase, keeping '
      'the current icon',
      build: buildCubit,
      act: (cubit) => cubit.rename('  Renovation  '),
      verify: (_) {
        verify(() => renameList('l1', name: 'Renovation', icon: null))
            .called(1);
      },
    );

    blocTest<ListDetailCubit, ListDetailState>(
      'deleteList delegates to DeleteListUseCase',
      build: buildCubit,
      act: (cubit) => cubit.deleteList(),
      verify: (_) {
        verify(() => deleteList('l1')).called(1);
      },
    );

    test('reorder shows the new order at once and keeps it when the stream '
        'reports the persisted order', () async {
      final ListDetailCubit cubit = buildCubit()..start();
      final List<ListDetailState> seen = <ListDetailState>[];
      final StreamSubscription<ListDetailState> sub = cubit.stream.listen(
        seen.add,
      );
      listController.add(_list());
      itemsController.add([
        _item('a', position: 0),
        _item('b', position: 1),
        _item('c', position: 2),
      ]);
      await pumpEventQueue();
      seen.clear();

      await cubit.reorder(0, 2); // a goes after c
      List<String> ids(ListDetailState s) => [
        for (final ListItem i in (s as ListDetailLoaded).items) i.id,
      ];
      expect(ids(cubit.state), ['b', 'c', 'a']);
      verify(() => reorderItems('l1', ['b', 'c', 'a'])).called(1);

      // The database reports the same order afterwards.
      itemsController.add([
        _item('b', position: 0),
        _item('c', position: 1),
        _item('a', position: 2),
      ]);
      await pumpEventQueue();

      // Never the old order again.
      for (final ListDetailState s in seen) {
        expect(ids(s), ['b', 'c', 'a']);
      }
      await sub.cancel();
      await cubit.close();
    });
  });
}
