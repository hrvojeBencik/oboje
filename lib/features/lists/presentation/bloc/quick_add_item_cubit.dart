import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/session/last_used_list.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/usecases/add_item_use_case.dart';
import '../../domain/usecases/watch_lists_use_case.dart';
import 'quick_add_item_state.dart';

/// Drives `QuickAddItemSheet`: the live lists stream (sorted
/// most-recently-updated first, the last-used list preselected), chip
/// selection, and adding the item. Matches `AddItem.dc.html`.
@injectable
class QuickAddItemCubit extends Cubit<QuickAddItemState> {
  QuickAddItemCubit(this._watchLists, this._addItem, this._lastUsedList)
    : super(const QuickAddItemState.loading());

  final WatchListsUseCase _watchLists;
  final AddItemUseCase _addItem;
  final LastUsedList _lastUsedList;

  StreamSubscription<List<ShoppingList>>? _subscription;

  /// Subscribes to the live lists stream. Safe to call again; the
  /// previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _watchLists().listen((List<ShoppingList> lists) {
      final List<ShoppingList> sorted = [...lists]
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      emit(QuickAddItemState.loaded(sorted, _resolveSelected(sorted)));
    });
  }

  /// Selects the chip for list [id].
  void select(String id) {
    final QuickAddItemState current = state;
    if (current is! QuickAddItemLoaded) return;
    emit(QuickAddItemState.loaded(current.lists, id));
  }

  /// Adds [text] (trimmed) to the currently-selected list and remembers
  /// it as the last-used list. Does nothing if [text] is blank or no
  /// list is selected (an empty list of lists).
  Future<void> add(String text) async {
    final String trimmed = text.trim();
    final QuickAddItemState current = state;
    if (trimmed.isEmpty || current is! QuickAddItemLoaded) return;
    final String? listId = current.selectedId;
    if (listId == null) return;
    await _addItem(listId, trimmed);
    _lastUsedList.set(listId);
  }

  /// Keeps the current selection if it's still among [lists]; otherwise
  /// falls back to the last-used list if it's present, then the first
  /// (most-recently-updated) list, then `null` if [lists] is empty.
  String? _resolveSelected(List<ShoppingList> lists) {
    final QuickAddItemState current = state;
    final String? currentSelected = current is QuickAddItemLoaded
        ? current.selectedId
        : null;
    if (currentSelected != null &&
        lists.any((ShoppingList l) => l.id == currentSelected)) {
      return currentSelected;
    }
    final String? lastUsed = _lastUsedList.listId;
    if (lastUsed != null && lists.any((ShoppingList l) => l.id == lastUsed)) {
      return lastUsed;
    }
    return lists.isEmpty ? null : lists.first.id;
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
