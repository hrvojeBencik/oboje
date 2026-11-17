import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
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
          Dismissible(
            key: ValueKey(items[i].id),
            direction: DismissDirection.endToStart,
            onUpdate: AppHaptics.swipeThreshold,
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
      padding: const EdgeInsets.only(right: AppSpacing.space6),
      color: context.colors.negativeSoft,
      child: Icon(Icons.delete_outline, color: context.colors.negative),
    );
  }
}
