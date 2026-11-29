import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/usecases/create_list_use_case.dart';
import '../../domain/usecases/delete_list_use_case.dart';
import '../../domain/usecases/reorder_lists_use_case.dart';
import '../../domain/usecases/watch_lists_use_case.dart';
import 'lists_state.dart';

/// Drives `ListsScreen`: the live lists stream, list creation, reorder,
/// and delete-with-undo.
@injectable
class ListsCubit extends Cubit<ListsState> {
  ListsCubit(
    this._watchLists,
    this._createList,
    this._deleteList,
    this._reorderLists,
    this._current,
  ) : super(const ListsState.loading());

  final WatchListsUseCase _watchLists;
  final CreateListUseCase _createList;
  final DeleteListUseCase _deleteList;
  final ReorderListsUseCase _reorderLists;
  final CurrentPartnership _current;

  /// Delay before a pending delete is actually sent to the repository.
  /// Mutable (rather than constructor-injected) so tests can shrink it
  /// instead of waiting out the real [kUndoDelay]; reset it in `tearDown`.
  static Duration undoDelay = kUndoDelay;

  StreamSubscription<List<ShoppingList>>? _subscription;
  Timer? _undoTimer;
  List<ShoppingList> _lastLists = const <ShoppingList>[];
  ShoppingList? _pendingDelete;

  /// Subscribes to the live lists stream. Safe to call again; the previous
  /// subscription is cancelled first.
  ///
  /// The Lists tab is only ever shown once paired, but `watchLists()`
  /// reads the active partnership id and throws synchronously if there
  /// isn't one — guard against that here instead of crashing (relevant to
  /// tests and any edge case where this is reached unpaired).
  void start() {
    if (!_current.isActive) {
      emit(const ListsState.error());
      return;
    }
    unawaited(_subscription?.cancel());
    _subscription = _watchLists().listen((List<ShoppingList> lists) {
      _lastLists = lists;
      emit(_buildState());
    }, onError: (Object _, StackTrace _) => emit(const ListsState.error()));
  }

  Future<void> createList(
    String name,
    String? icon,
    ListType type, {
    int? budgetMinor,
    List<String> items = const <String>[],
  }) => _createList(
    name: name,
    icon: icon,
    type: type,
    budgetMinor: budgetMinor,
    items: items,
  );

  /// Removes the list with [id] from view immediately and schedules its
  /// repository deletion after [undoDelay] unless [undoDelete] cancels it
  /// first. A delete already pending is flushed (committed right away)
  /// before this one starts, matching a real swipe-then-swipe-again.
  void deleteList(String id) {
    final ShoppingList? list = _find(id);
    if (list == null) return;
    unawaited(_flushPendingDelete());
    _pendingDelete = list;
    emit(_buildState());
    _undoTimer = Timer(undoDelay, () {
      _pendingDelete = null;
      unawaited(_deleteList(id));
    });
  }

  /// Cancels the pending delete and restores the list to view.
  void undoDelete() {
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    emit(_buildState());
  }

  /// [newIndex] is already adjusted for the item's removal at [oldIndex]
  /// (the semantics of `ReorderableListView.onReorderItem`).
  ///
  /// The new order is shown at once (optimistically); the database stream
  /// later reports the same order, so dropping a card never flashes the old
  /// one while the write round-trips.
  Future<void> reorder(int oldIndex, int newIndex) {
    final ListsState current = state;
    if (current is! ListsLoaded) return Future<void>.value();
    final List<ShoppingList> visible = [...current.lists];
    if (oldIndex < 0 || oldIndex >= visible.length) {
      return Future<void>.value();
    }
    visible.insert(newIndex, visible.removeAt(oldIndex));
    final Iterator<ShoppingList> order = <ShoppingList>[
      for (int i = 0; i < visible.length; i++) visible[i].copyWith(position: i),
    ].iterator;
    final Set<String> visibleIds = {for (final l in visible) l.id};
    // Visible lists take the visible slots in the new order; a list that is
    // pending deletion stays where it is.
    _lastLists = [
      for (final ShoppingList l in _lastLists)
        if (visibleIds.contains(l.id) && order.moveNext()) order.current else l,
    ];
    emit(_buildState());
    return _reorderLists([for (final ShoppingList l in visible) l.id]);
  }

  ShoppingList? _find(String id) {
    for (final ShoppingList list in _lastLists) {
      if (list.id == id) return list;
    }
    return null;
  }

  ListsState _buildState() {
    final ShoppingList? pending = _pendingDelete;
    if (pending == null) {
      return ListsState.loaded(_lastLists);
    }
    return ListsState.loaded([
      for (final l in _lastLists)
        if (l.id != pending.id) l,
    ], pendingDelete: pending);
  }

  /// Commits a still-pending delete to the repository immediately (used
  /// when a new delete arrives, and when the cubit is closed so a pending
  /// delete is never silently lost).
  Future<void> _flushPendingDelete() async {
    final ShoppingList? pending = _pendingDelete;
    if (pending == null) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    await _deleteList(pending.id);
  }

  @override
  Future<void> close() async {
    await _flushPendingDelete();
    await _subscription?.cancel();
    return super.close();
  }
}
