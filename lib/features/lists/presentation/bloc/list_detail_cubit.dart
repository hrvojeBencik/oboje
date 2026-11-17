import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/session/last_used_list.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/list_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/usecases/add_item_use_case.dart';
import '../../domain/usecases/delete_item_use_case.dart';
import '../../domain/usecases/delete_list_use_case.dart';
import '../../domain/usecases/rename_list_use_case.dart';
import '../../domain/usecases/reorder_items_use_case.dart';
import '../../domain/usecases/set_checked_use_case.dart';
import '../../domain/usecases/set_list_budget_use_case.dart';
import '../../domain/usecases/watch_items_use_case.dart';
import '../../domain/usecases/watch_list_use_case.dart';
import 'list_detail_state.dart';
import '../../../../core/util/first_name.dart';

/// Drives `ListDetailScreen`: the live list + items streams, add item,
/// toggle, delete-with-undo, reorder among unchecked items, rename and
/// delete-list. `listId` is a `@factoryParam`, so this is resolved with
/// `getIt<ListDetailCubit>(param1: listId)`.
@injectable
class ListDetailCubit extends Cubit<ListDetailState> {
  ListDetailCubit(
    @factoryParam this.listId,
    this._watchList,
    this._watchItems,
    this._addItemUseCase,
    this._setChecked,
    this._deleteItemUseCase,
    this._reorderItems,
    this._renameListUseCase,
    this._deleteListUseCase,
    this._db,
    this._current,
    this._lastUsedList,
    this._setListBudget,
  ) : super(const ListDetailState.loading());

  final String listId;
  final WatchListUseCase _watchList;
  final WatchItemsUseCase _watchItems;
  final AddItemUseCase _addItemUseCase;
  final SetCheckedUseCase _setChecked;
  final DeleteItemUseCase _deleteItemUseCase;
  final ReorderItemsUseCase _reorderItems;
  final RenameListUseCase _renameListUseCase;
  final DeleteListUseCase _deleteListUseCase;
  final AppDatabase _db;
  final CurrentPartnership _current;
  final LastUsedList _lastUsedList;
  final SetListBudgetUseCase _setListBudget;

  /// Delay before a pending item delete is actually sent to the
  /// repository. Mutable (rather than constructor-injected) so tests can
  /// shrink it instead of waiting out the real 8 seconds; reset it in
  /// `tearDown`.
  static Duration undoDelay = const Duration(seconds: 8);

  StreamSubscription<({ShoppingList? list, List<ListItem> items})>?
  _subscription;
  Timer? _undoTimer;
  ShoppingList? _lastList;
  List<ListItem> _lastItems = const <ListItem>[];
  ListItem? _pendingDelete;
  String? _partnerName;
  String? _myName;

  /// Subscribes to the live list + items streams and kicks off a
  /// one-shot load of both display names (for the header's "shared with"
  /// caption and item assignee avatars). Safe to call again; the previous
  /// subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription =
        combineLatest(
          _watchList(listId),
          _watchItems(listId),
          (ShoppingList? list, List<ListItem> items) =>
              (list: list, items: items),
        ).listen(
          (({ShoppingList? list, List<ListItem> items}) data) {
            _lastList = data.list;
            _lastItems = data.items;
            emit(_buildState());
          },
          onError: (Object _, StackTrace _) =>
              emit(const ListDetailState.missing()),
        );
    unawaited(_loadNames());
  }

  Future<void> addItem(String text) async {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _addItemUseCase(listId, trimmed);
    _lastUsedList.set(listId);
  }

  Future<void> toggle(ListItem item) => _setChecked(item.id, !item.isChecked);

  /// Removes the item with [id] from view immediately and schedules its
  /// repository deletion after [undoDelay] unless [undoDelete] cancels it
  /// first. A delete already pending is flushed (committed right away)
  /// before this one starts, matching a real swipe-then-swipe-again.
  void deleteItem(String id) {
    final ListItem? item = _find(id);
    if (item == null) return;
    unawaited(_flushPendingDelete());
    _pendingDelete = item;
    emit(_buildState());
    _undoTimer = Timer(undoDelay, () {
      _pendingDelete = null;
      unawaited(_deleteItemUseCase(id));
    });
  }

  /// Cancels the pending delete and restores the item to view.
  void undoDelete() {
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    emit(_buildState());
  }

  /// [oldIndex]/[newIndex] index only the unchecked items (checked items
  /// are not draggable), matching `ReorderableListView.onReorderItem`
  /// semantics for the unchecked-only list.
  ///
  /// The new order is shown at once (optimistically) and the same order is
  /// what the database stream later reports, so dropping an item never
  /// flashes the old order while the write round-trips.
  Future<void> reorder(int oldIndex, int newIndex) {
    final ListDetailState current = state;
    if (current is! ListDetailLoaded) return Future<void>.value();
    final List<ListItem> unchecked = [
      for (final ListItem item in _lastItems)
        if (!item.isChecked && item.id != _pendingDelete?.id) item,
    ];
    if (oldIndex < 0 || oldIndex >= unchecked.length) {
      return Future<void>.value();
    }
    unchecked.insert(newIndex, unchecked.removeAt(oldIndex));
    final Iterator<ListItem> order = <ListItem>[
      for (int i = 0; i < unchecked.length; i++)
        unchecked[i].copyWith(position: i),
    ].iterator;
    // Unchecked items take the unchecked slots in the new order; checked
    // items stay where they are.
    _lastItems = [
      for (final ListItem item in _lastItems)
        if (item.isChecked || item.id == _pendingDelete?.id)
          item
        else if (order.moveNext())
          order.current
        else
          item,
    ];
    emit(_buildState());
    return _reorderItems(listId, [for (final ListItem i in unchecked) i.id]);
  }

  Future<void> rename(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return Future<void>.value();
    return _renameListUseCase(listId, name: trimmed, icon: _lastList?.icon);
  }

  /// Sets the list's budget (minor units), or clears it with `null`.
  Future<void> setBudget(int? budgetMinor) =>
      _setListBudget(listId, budgetMinor);

  Future<void> deleteList() => _deleteListUseCase(listId);

  Future<void> _loadNames() async {
    final String? myId = _current.userId;
    final String? partnerId = _current.partnerId;
    final ProfileRow? mine = myId == null
        ? null
        : await _db.partnershipDao.getProfile(myId);
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    _myName = firstNameOrNull(mine?.displayName);
    _partnerName = firstNameOrNull(partner?.displayName);
    // Only re-emit if the list/items stream has already produced a real
    // state; otherwise the names are simply picked up whenever it does,
    // avoiding a spurious `missing` emission if this resolves first.
    if (!isClosed && state is ListDetailLoaded) emit(_buildState());
  }

  ListItem? _find(String id) {
    for (final ListItem item in _lastItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  ListDetailState _buildState() {
    final ShoppingList? list = _lastList;
    if (list == null) return const ListDetailState.missing();
    final ListItem? pending = _pendingDelete;
    final List<ListItem> items = pending == null
        ? _lastItems
        : [
            for (final ListItem item in _lastItems)
              if (item.id != pending.id) item,
          ];
    return ListDetailState.loaded(
      list,
      items,
      pendingDelete: pending,
      partnerName: _partnerName,
      myName: _myName,
    );
  }

  /// Commits a still-pending delete to the repository immediately (used
  /// when a new delete arrives, and when the cubit is closed so a pending
  /// delete is never silently lost).
  Future<void> _flushPendingDelete() async {
    final ListItem? pending = _pendingDelete;
    if (pending == null) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    await _deleteItemUseCase(pending.id);
  }

  @override
  Future<void> close() async {
    await _flushPendingDelete();
    await _subscription?.cancel();
    return super.close();
  }
}
