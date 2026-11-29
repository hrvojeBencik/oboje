import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/util/undo_snackbar.dart';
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
  /// shrink it instead of waiting out the real [kUndoDelay]; reset it in
  /// `tearDown`.
  static Duration undoDelay = kUndoDelay;

  StreamSubscription<({ShoppingList? list, List<ListItem> items})>?
  _subscription;
  Timer? _undoTimer;
  ShoppingList? _lastList;
  List<ListItem> _lastItems = const <ListItem>[];
  List<ListItem> _pendingDeletes = const <ListItem>[];
  final Set<String> _committingIds = <String>{};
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
            final Set<String> present = <String>{
              for (final ListItem i in data.items) i.id,
            };
            _committingIds.retainWhere(present.contains);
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
    _scheduleDelete(<ListItem>[item]);
  }

  /// Removes every ticked item at once, with the same single Undo window
  /// as [deleteItem] (one [undoDelete] brings them all back). Used by the
  /// "Clear ticked items" action after logging a trip as an expense.
  void clearChecked() {
    final List<ListItem> checked = <ListItem>[
      for (final ListItem i in _lastItems)
        if (i.isChecked && !_isPending(i.id)) i,
    ];
    if (checked.isEmpty) return;
    _scheduleDelete(checked);
  }

  /// How many items are currently waiting out the undo window.
  int get pendingDeleteCount => _pendingDeletes.length;

  bool _isPending(String id) => _pendingDeletes.any((ListItem i) => i.id == id);

  bool _isHidden(String id) => _isPending(id) || _committingIds.contains(id);

  void _scheduleDelete(List<ListItem> items) {
    unawaited(_flushPendingDelete());
    _pendingDeletes = items;
    emit(_buildState());
    _undoTimer = Timer(undoDelay, () {
      final List<ListItem> due = _pendingDeletes;
      _pendingDeletes = const <ListItem>[];
      unawaited(_commitDeletes(due));
    });
  }

  /// Sends [items] to the repository. Until the items stream stops
  /// reporting them they stay hidden, so a state emitted in that gap (the
  /// next swipe flushes the previous delete and emits at once) does not
  /// bring a just-deleted row back for a frame.
  Future<void> _commitDeletes(List<ListItem> items) async {
    _committingIds.addAll(<String>[for (final ListItem i in items) i.id]);
    for (final ListItem i in items) {
      await _deleteItemUseCase(i.id);
    }
  }

  /// Cancels the pending delete and restores the item(s) to view.
  void undoDelete() {
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDeletes = const <ListItem>[];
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
        if (!item.isChecked && !_isPending(item.id)) item,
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
        if (item.isChecked || _isPending(item.id))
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
    final List<ListItem> hidden = <ListItem>[
      for (final ListItem item in _lastItems)
        if (_isHidden(item.id)) item,
    ];
    // The counts come from the database, which still holds the hidden
    // items; keep the header in step with the rows.
    final ShoppingList shown = hidden.isEmpty
        ? list
        : list.copyWith(
            openCount: math.max(
              0,
              list.openCount -
                  hidden.where((ListItem i) => !i.isChecked).length,
            ),
            totalCount: math.max(0, list.totalCount - hidden.length),
          );
    return ListDetailState.loaded(
      shown,
      hidden.isEmpty
          ? _lastItems
          : [
              for (final ListItem item in _lastItems)
                if (!_isHidden(item.id)) item,
            ],
      pendingDelete: _pendingDeletes.isEmpty ? null : _pendingDeletes.first,
      partnerName: _partnerName,
      myName: _myName,
    );
  }

  /// Commits a still-pending delete to the repository immediately (used
  /// when a new delete arrives, and when the cubit is closed so a pending
  /// delete is never silently lost).
  Future<void> _flushPendingDelete() async {
    final List<ListItem> pending = _pendingDeletes;
    if (pending.isEmpty) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDeletes = const <ListItem>[];
    await _commitDeletes(pending);
  }

  @override
  Future<void> close() async {
    await _flushPendingDelete();
    await _subscription?.cancel();
    return super.close();
  }
}
