import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/list_item.dart';
import 'list_item_row.dart';

/// The checked items of a list, under a "Done" caption divider, matching
/// `ListDetailSimple.dc.html` / `ListDetailComplex.dc.html`. Each row is
/// swipe-to-delete but not draggable — see `ListItemsSection` for the
/// reorderable unchecked items this follows within the same `AppCard`.
/// Renders nothing when there are no checked items.
class DoneItemsSection extends StatelessWidget {
  const DoneItemsSection({
    super.key,
    required this.items,
    required this.listType,
    required this.currency,
    required this.myName,
    required this.partnerName,
    required this.onToggle,
    required this.onDeleteItem,
    required this.onOpenDetail,
  });

  final List<ListItem> items;
  final ListType listType;
  final String currency;
  final String? myName;
  final String? partnerName;
  final ValueChanged<ListItem> onToggle;
  final ValueChanged<String> onDeleteItem;
  final ValueChanged<ListItem> onOpenDetail;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.s16,
              vertical: AppSizes.s8,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.doneSection, style: AppTextStyles.caption),
            ),
          ),
        ),
        for (int i = 0; i < items.length; i++)
          Dismissible(
            key: ValueKey(items[i].id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDeleteItem(items[i].id),
            background: const _DeleteBackground(),
            child: ListItemRow(
              item: items[i],
              listType: listType,
              currency: currency,
              myName: myName,
              partnerName: partnerName,
              onToggle: onToggle,
              onOpenDetail: onOpenDetail,
              showDivider: i < items.length - 1,
            ),
          ),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSizes.s24),
      color: AppColors.dangerSoft,
      child: const Icon(Icons.delete_outline, color: AppColors.danger),
    );
  }
}
