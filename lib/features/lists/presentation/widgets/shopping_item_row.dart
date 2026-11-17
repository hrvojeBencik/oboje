import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../domain/entities/list_item.dart';

/// Row height floor in shopping mode (generous tap target).
const double kShoppingRowHeight = 64;

/// One big, calm row in shopping mode: a 32px check box, the text in
/// `title` and, on complex lists, the price on the right when set. The
/// whole row is the tap target. Checked rows are dimmed and struck through.
class ShoppingItemRow extends StatelessWidget {
  const ShoppingItemRow({
    super.key,
    required this.item,
    required this.listType,
    required this.currency,
    required this.onToggle,
  });

  final ListItem item;
  final ListType listType;
  final String currency;
  final ValueChanged<ListItem> onToggle;

  void _tap() {
    if (item.isChecked) {
      AppHaptics.selection();
    } else {
      AppHaptics.toggleOn();
    }
    onToggle(item);
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Duration base = context.motion(AppMotion.durationBase);
    final bool checked = item.isChecked;
    final int? cost = listType == ListType.complex ? item.estimatedCost : null;
    return Semantics(
      checked: checked,
      button: true,
      label: item.text,
      excludeSemantics: true,
      onTap: _tap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: AnimatedOpacity(
          duration: base,
          curve: AppMotion.easeStandard,
          opacity: checked ? 0.55 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kShoppingRowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space2,
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: base,
                    curve: AppMotion.easeStandard,
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: checked ? c.accent : c.accent.withValues(alpha: 0),
                      border: Border.all(
                        color: checked ? c.accent : c.textMuted,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                    ),
                    child: checked
                        ? Icon(Icons.check, size: 22, color: c.onAccent)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.space4),
                  Expanded(
                    child: Text(
                      item.text,
                      style: context.textStyles.title.copyWith(
                        decoration: checked ? TextDecoration.lineThrough : null,
                        decorationColor: c.textMuted,
                      ),
                    ),
                  ),
                  if (cost != null) ...[
                    const SizedBox(width: AppSpacing.space3),
                    AppTabularText(
                      formatMoney(cost, currency: currency),
                      style: context.textStyles.label,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
