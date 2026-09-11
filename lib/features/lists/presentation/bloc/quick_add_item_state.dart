import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/shopping_list.dart';

part 'quick_add_item_state.freezed.dart';

/// UI state for [QuickAddItemCubit](quick_add_item_cubit.dart), matching
/// `AddItem.dc.html`.
@freezed
sealed class QuickAddItemState with _$QuickAddItemState {
  const factory QuickAddItemState.loading() = QuickAddItemLoading;

  /// [lists] is sorted most-recently-updated first. [selectedId] is the
  /// chip currently selected — the last-used list when it still exists,
  /// otherwise the first (most-recently-updated) list — or `null` when
  /// [lists] is empty.
  const factory QuickAddItemState.loaded(
    List<ShoppingList> lists,
    String? selectedId,
  ) = QuickAddItemLoaded;
}

/// Convenience accessor for the currently-selected list.
extension QuickAddItemLoadedX on QuickAddItemLoaded {
  /// The list matching [QuickAddItemLoaded.selectedId], or `null` if
  /// nothing is selected.
  ShoppingList? get selectedList {
    for (final ShoppingList list in lists) {
      if (list.id == selectedId) return list;
    }
    return null;
  }
}
