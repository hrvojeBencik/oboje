import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/list_item.dart';
import '../../domain/entities/shopping_list.dart';

part 'list_detail_state.freezed.dart';

/// UI state for [ListDetailCubit](list_detail_cubit.dart), matching
/// `ListDetailSimple.dc.html` / `ListDetailComplex.dc.html`.
@freezed
sealed class ListDetailState with _$ListDetailState {
  const factory ListDetailState.loading() = ListDetailLoading;

  /// [items] excludes [pendingDelete] (removed from view optimistically,
  /// before the repository delete actually runs); when [pendingDelete] is
  /// non-null the screen shows an undo SnackBar for it. [partnerName] and
  /// [myName] come from a one-shot `PartnershipDao.getProfile` read
  /// (`null` until loaded, or when the profile isn't known yet) and feed
  /// the header's "shared with" caption and item assignee avatars.
  const factory ListDetailState.loaded(
    ShoppingList list,
    List<ListItem> items, {
    ListItem? pendingDelete,
    String? partnerName,
    String? myName,
  }) = ListDetailLoaded;

  /// The list doesn't exist (deleted, or a stale id): the screen shows
  /// nothing and pops back.
  const factory ListDetailState.missing() = ListDetailMissing;
}
