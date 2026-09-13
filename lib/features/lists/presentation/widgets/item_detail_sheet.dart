import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../attachments/presentation/widgets/attachment_gallery.dart';
import '../bloc/item_detail_cubit.dart';
import '../bloc/item_detail_state.dart';
import 'assignee_picker_row.dart';
import 'cost_editor_sheet.dart';
import 'due_date_picker_row.dart';
import 'item_detail_fields.dart';
import 'purchase_button.dart';

/// Opens the item detail sheet for [itemId], matching `ItemDetail.dc.html`.
///
/// Marking an item purchased with a non-null estimated cost is handled
/// globally by `PurchaseToExpenseBridge`
/// (../../../finance/data/purchase_to_expense_bridge.dart), which listens
/// on `AppEventBus` for `ItemPurchased`
/// (../../domain/events/item_purchased.dart) regardless of whether this
/// sheet is open, so this function doesn't need a callback for it.
Future<void> showItemDetailSheet(BuildContext context, String itemId) {
  final ItemDetailCubit cubit = getIt<ItemDetailCubit>(param1: itemId)..start();
  return AppBottomSheet.show<void>(
    context,
    child: BlocProvider<ItemDetailCubit>.value(
      value: cubit,
      child: const ItemDetailSheet(),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// Sheet body: editable heading/description/url fields, photos, due
/// date, estimated cost, assignee and the purchase button. Pops itself
/// once the item disappears.
class ItemDetailSheet extends StatelessWidget {
  const ItemDetailSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ItemDetailCubit cubit = context.read<ItemDetailCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    return BlocConsumer<ItemDetailCubit, ItemDetailState>(
      listener: (context, state) {
        if (state is ItemDetailMissing) Navigator.of(context).maybePop();
      },
      builder: (context, state) {
        if (state is! ItemDetailLoaded) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSizes.s16,
          children: [
            ItemDetailFields(item: state.item),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.s8,
              children: [
                Text(l10n.photos, style: AppTextStyles.label),
                AttachmentGallery(
                  attachments: state.attachments,
                  fileFor: cubit.fileFor,
                  onAddPhoto: (fromCamera) =>
                      cubit.addPhoto(fromCamera: fromCamera),
                  onRemove: cubit.removePhoto,
                ),
              ],
            ),
            DueDatePickerRow(
              dueDate: state.item.dueDate,
              onChanged: cubit.setDueDate,
            ),
            EstimatedCostRow(
              estimatedCost: state.item.estimatedCost,
              currency: currency,
              onChanged: cubit.setCost,
            ),
            AssigneePickerRow(
              assignedTo: state.item.assignedTo,
              onChanged: cubit.setAssignee,
              myName: state.myName,
              partnerName: state.partnerName,
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.s8),
              child: PurchaseButton(
                purchased: state.item.isPurchased,
                onToggle: cubit.togglePurchased,
              ),
            ),
          ],
        );
      },
    );
  }
}
