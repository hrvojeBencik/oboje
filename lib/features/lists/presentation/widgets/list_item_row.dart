import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_check_row.dart';
import '../../domain/entities/list_item.dart';
import 'complex_item_meta.dart';

/// One row in `ListItemsSection` / `DoneItemsSection`: an [AppCheckRow]
/// with, for complex lists, a [ComplexItemMeta] line under the text.
///
/// The checkbox always toggles via [onToggle]. For complex lists, tapping
/// the text calls [onOpenDetail] instead (a no-op until Task 5 adds the
/// item detail sheet); simple lists have nothing to open, so the text
/// keeps the default toggle-on-tap behavior.
class ListItemRow extends StatelessWidget {
  const ListItemRow({
    super.key,
    required this.item,
    required this.listType,
    required this.currency,
    required this.myName,
    required this.partnerName,
    required this.onToggle,
    required this.onOpenDetail,
    this.showDivider = true,
  });

  final ListItem item;
  final ListType listType;
  final String currency;
  final String? myName;
  final String? partnerName;
  final ValueChanged<ListItem> onToggle;
  final ValueChanged<ListItem> onOpenDetail;

  /// Whether to draw the bottom divider line (suppressed for the very
  /// last row in the merged unchecked + Done + checked list).
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final bool isComplex = listType == ListType.complex;
    return DecoratedBox(
      decoration: showDivider
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            )
          : const BoxDecoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12),
        child: AppCheckRow(
          text: item.text,
          checked: item.isChecked,
          onChanged: (_) => onToggle(item),
          onTextTap: isComplex ? () => onOpenDetail(item) : null,
          meta: isComplex
              ? ComplexItemMeta(
                  item: item,
                  currency: currency,
                  myName: myName,
                  partnerName: partnerName,
                )
              : null,
        ),
      ),
    );
  }
}
