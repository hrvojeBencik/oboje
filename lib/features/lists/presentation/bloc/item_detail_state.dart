import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../attachments/domain/entities/attachment.dart';
import '../../domain/entities/list_item.dart';

part 'item_detail_state.freezed.dart';

/// UI state for [ItemDetailCubit](item_detail_cubit.dart), matching
/// `ItemDetail.dc.html`.
@freezed
sealed class ItemDetailState with _$ItemDetailState {
  const factory ItemDetailState.loading() = ItemDetailLoading;

  /// [partnerName] and [myName] come from a one-shot
  /// `PartnershipDao.getProfile` read (`null` until loaded, or when the
  /// profile isn't known yet) and feed the assignee row's chip labels.
  const factory ItemDetailState.loaded(
    ListItem item,
    List<Attachment> attachments, {
    String? partnerName,
    String? myName,
  }) = ItemDetailLoaded;

  /// The item doesn't exist (deleted, or a stale id): the sheet closes
  /// itself.
  const factory ItemDetailState.missing() = ItemDetailMissing;
}

/// One-shot signal from [ItemDetailCubit] to the sheet. Carried on a
/// separate `Stream` rather than folded into [ItemDetailState] because it
/// must fire exactly once per occurrence (a SnackBar) instead of being
/// replayed on every rebuild the way a state value would be.
enum ItemDetailEffect {
  /// The item was just marked purchased and had a non-null estimated
  /// cost: show "Added to your purchases" with a disabled "Add expense"
  /// action.
  purchasedWithCost,
}
