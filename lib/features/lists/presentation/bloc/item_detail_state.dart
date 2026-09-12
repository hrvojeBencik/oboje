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
