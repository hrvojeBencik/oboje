import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_swipe_to_delete.dart';
import '../../domain/entities/list_item.dart';
import 'list_item_row.dart';
import 'list_items_section.dart' show kItemsSwipePeekKey;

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
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.colors.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space2,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.doneSection, style: context.textStyles.caption),
            ),
          ),
        ),
        for (int i = 0; i < items.length; i++)
          AppSwipeToDelete(
            key: ValueKey(items[i].id),
            // Always the card's bottom; never its top (the Done caption is).
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(
                i == items.length - 1 ? AppRadius.radiusMd : 0,
              ),
            ),
            peekKey: i == 0 ? kItemsSwipePeekKey : null,
            onDismissed: () => onDeleteItem(items[i].id),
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
