import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/util/undo_snackbar.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/usecases/create_list_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/delete_list_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/reorder_lists_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:oboje_app/features/lists/presentation/bloc/lists_cubit.dart';
import 'package:oboje_app/features/lists/presentation/bloc/lists_state.dart';

class _MockWatchLists extends Mock implements WatchListsUseCase {}

class _MockCreateList extends Mock implements CreateListUseCase {}

class _MockDeleteList extends Mock implements DeleteListUseCase {}

class _MockReorderLists extends Mock implements ReorderListsUseCase {}

ShoppingList _list(String id, {String name = 'Groceries', int position = 0}) {
  return ShoppingList(
    id: id,
    name: name,
    type: ListType.simple,
    position: position,
    createdBy: 'u1',
    updatedAt: DateTime.utc(2026, 1, 1),
    openCount: 3,
    totalCount: 5,
  );
}

void main() {
  late _MockWatchLists watchLists;
  late _MockCreateList createList;
  late _MockDeleteList deleteList;
  late _MockReorderLists reorderLists;
  late CurrentPartnership current;
  late StreamController<List<ShoppingList>> controller;

  ListsCubit buildCubit() =>
      ListsCubit(watchLists, createList, deleteList, reorderLists, current);

  setUp(() {
    watchLists = _MockWatchLists();
    createList = _MockCreateList();
    deleteList = _MockDeleteList();
    reorderLists = _MockReorderLists();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    controller = StreamController<List<ShoppingList>>.broadcast();
    when(() => watchLists()).thenAnswer((_) => controller.stream);
    when(() => deleteList(any())).thenAnswer((_) async {});
    when(() => reorderLists(any())).thenAnswer((_) async {});
    ListsCubit.undoDelay = const Duration(milliseconds: 20);
  });

  tearDown(() async {
    ListsCubit.undoDelay = kUndoDelay;
    await controller.close();
  });

  group('ListsCubit', () {
    blocTest<ListsCubit, ListsState>(
      'start subscribes and emits loaded once the stream delivers lists',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        controller.add([_list('l1')]);
      },
      expect: () => [
        ListsState.loaded([_list('l1')]),
      ],
    );

    blocTest<ListsCubit, ListsState>(
      'start emits error when the stream errors',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        controller.addError(Exception('boom'));
      },
      expect: () => const [ListsState.error()],
    );

    blocTest<ListsCubit, ListsState>(
      'start emits error instead of crashing when there is no active '
      'partnership (watchLists() would otherwise throw synchronously)',
      setUp: () => current.clear(),
      build: buildCubit,
      act: (cubit) => cubit.start(),
      expect: () => const [ListsState.error()],
      verify: (_) {
        verifyNever(() => watchLists());
      },
    );

    blocTest<ListsCubit, ListsState>(
      'createList delegates to CreateListUseCase',
      setUp: () {
        when(
          () => createList(
            name: 'Groceries',
            icon: null,
            type: ListType.simple,
            budgetMinor: null,
          ),
        ).thenAnswer((_) async => _list('l1'));
      },
      build: buildCubit,
      act: (cubit) => cubit.createList('Groceries', null, ListType.simple),
      expect: () => const <ListsState>[],
      verify: (_) {
        verify(
          () => createList(
            name: 'Groceries',
            icon: null,
            type: ListType.simple,
            budgetMinor: null,
          ),
        ).called(1);
      },
    );

    blocTest<ListsCubit, ListsState>(
      'deleteList removes the list from view immediately, keeps it as '
      'pendingDelete, and commits the repository delete after undoDelay',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        controller.add([_list('l1'), _list('l2', name: 'Renovation')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteList('l1');
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      expect: () => [
        ListsState.loaded([_list('l1'), _list('l2', name: 'Renovation')]),
        ListsState.loaded([
          _list('l2', name: 'Renovation'),
        ], pendingDelete: _list('l1')),
      ],
      verify: (_) {
        verify(() => deleteList('l1')).called(1);
      },
    );

    blocTest<ListsCubit, ListsState>(
      'undoDelete cancels the pending delete before undoDelay elapses',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        controller.add([_list('l1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteList('l1');
        cubit.undoDelete();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      expect: () => [
        ListsState.loaded([_list('l1')]),
        ListsState.loaded(const <ShoppingList>[], pendingDelete: _list('l1')),
        ListsState.loaded([_list('l1')]),
      ],
      verify: (_) {
        verifyNever(() => deleteList(any()));
      },
    );

    test(
      'close() flushes a still-pending delete instead of dropping it',
      () async {
        ListsCubit.undoDelay = const Duration(seconds: 30);
        final cubit = buildCubit();
        cubit.start();
        controller.add([_list('l1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteList('l1');

        await cubit.close();

        verify(() => deleteList('l1')).called(1);
      },
    );

    blocTest<ListsCubit, ListsState>(
      'reorder maps the visible index change to CreateListUseCase ids and '
      'calls ReorderListsUseCase',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        controller.add([
          _list('l1', name: 'A'),
          _list('l2', name: 'B'),
          _list('l3', name: 'C'),
        ]);
        await Future<void>.delayed(Duration.zero);
        await cubit.reorder(0, 2);
      },
      verify: (_) {
        verify(() => reorderLists(['l2', 'l3', 'l1'])).called(1);
      },
    );
  });
}
