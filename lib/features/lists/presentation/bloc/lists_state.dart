import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/shopping_list.dart';

part 'lists_state.freezed.dart';

/// UI state for [ListsCubit](lists_cubit.dart), matching `Lists.dc.html` /
/// `EmptyLists.dc.html`.
@freezed
sealed class ListsState with _$ListsState {
  const factory ListsState.loading() = ListsLoading;

  /// [lists] excludes [pendingDelete] (removed from view optimistically,
  /// before the repository delete actually runs); when [pendingDelete] is
  /// non-null the screen shows an undo SnackBar for it.
  const factory ListsState.loaded(
    List<ShoppingList> lists, {
    ShoppingList? pendingDelete,
  }) = ListsLoaded;

  const factory ListsState.error() = ListsError;
}
