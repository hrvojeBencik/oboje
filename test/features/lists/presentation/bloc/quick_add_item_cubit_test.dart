import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/last_used_list.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/usecases/add_item_use_case.dart';
import 'package:twogether_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:twogether_app/features/lists/presentation/bloc/quick_add_item_cubit.dart';
import 'package:twogether_app/features/lists/presentation/bloc/quick_add_item_state.dart';

class _MockWatchLists extends Mock implements WatchListsUseCase {}

class _MockAddItem extends Mock implements AddItemUseCase {}

ShoppingList _list(
  String id, {
  String name = 'Groceries',
  DateTime? updatedAt,
}) {
  return ShoppingList(
    id: id,
    name: name,
    type: ListType.simple,
    position: 0,
    createdBy: 'u1',
    updatedAt: updatedAt ?? DateTime.utc(2026, 1, 1),
  );
}

ListItem _item(String id, {String text = 'Bread'}) {
  return ListItem(
    id: id,
    listId: 'l1',
    text: text,
    isChecked: false,
    position: 0,
    createdBy: 'u1',
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

void main() {
  late _MockWatchLists watchLists;
  late _MockAddItem addItem;
  late LastUsedList lastUsedList;
  late StreamController<List<ShoppingList>> controller;

  QuickAddItemCubit buildCubit() =>
      QuickAddItemCubit(watchLists, addItem, lastUsedList);

  setUp(() {
    watchLists = _MockWatchLists();
    addItem = _MockAddItem();
    lastUsedList = LastUsedList();
    controller = StreamController<List<ShoppingList>>.broadcast();
    when(() => watchLists()).thenAnswer((_) => controller.stream);
    when(() => addItem(any(), any())).thenAnswer((_) async => _item('i1'));
  });

  tearDown(() async {
    await controller.close();
  });

  group('QuickAddItemCubit', () {
    blocTest<QuickAddItemCubit, QuickAddItemState>(
      'start sorts lists most-recently-updated first and preselects the '
      'first one when there is no last-used list',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        controller.add([
          _list('l1', name: 'Groceries', updatedAt: DateTime.utc(2026, 1, 1)),
          _list('l2', name: 'Renovation', updatedAt: DateTime.utc(2026, 1, 3)),
        ]);
      },
      expect: () => [
        QuickAddItemState.loaded([
          _list('l2', name: 'Renovation', updatedAt: DateTime.utc(2026, 1, 3)),
          _list('l1', name: 'Groceries', updatedAt: DateTime.utc(2026, 1, 1)),
        ], 'l2'),
      ],
    );

    blocTest<QuickAddItemCubit, QuickAddItemState>(
      'start preselects the last-used list even if it is not the most '
      'recently updated one',
      setUp: () => lastUsedList.set('l1'),
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        controller.add([
          _list('l1', name: 'Groceries', updatedAt: DateTime.utc(2026, 1, 1)),
          _list('l2', name: 'Renovation', updatedAt: DateTime.utc(2026, 1, 3)),
        ]);
      },
      expect: () => [
        QuickAddItemState.loaded([
          _list('l2', name: 'Renovation', updatedAt: DateTime.utc(2026, 1, 3)),
          _list('l1', name: 'Groceries', updatedAt: DateTime.utc(2026, 1, 1)),
        ], 'l1'),
      ],
    );

    blocTest<QuickAddItemCubit, QuickAddItemState>(
      'select changes the selected chip without touching the list order',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        controller.add([_list('l1'), _list('l2', name: 'Renovation')]);
        await Future<void>.delayed(Duration.zero);
        cubit.select('l2');
      },
      skip: 1,
      expect: () => [
        QuickAddItemState.loaded([
          _list('l1'),
          _list('l2', name: 'Renovation'),
        ], 'l2'),
      ],
    );

    blocTest<QuickAddItemCubit, QuickAddItemState>(
      'add trims the text and delegates to AddItemUseCase with the '
      'selected list, then remembers it as last-used',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        controller.add([_list('l1'), _list('l2', name: 'Renovation')]);
        await Future<void>.delayed(Duration.zero);
        cubit.select('l2');
        await cubit.add('  Bread  ');
      },
      verify: (_) {
        verify(() => addItem('l2', 'Bread')).called(1);
        expect(lastUsedList.listId, 'l2');
      },
    );

    blocTest<QuickAddItemCubit, QuickAddItemState>(
      'add does nothing for blank text',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        controller.add([_list('l1')]);
        await Future<void>.delayed(Duration.zero);
        await cubit.add('   ');
      },
      verify: (_) {
        verifyNever(() => addItem(any(), any()));
        expect(lastUsedList.listId, isNull);
      },
    );
  });
}
