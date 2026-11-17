import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';
import 'app_pressable.dart';

/// One option of a small picker sheet: optional [leading], the [label], and a check when
/// [selected] (or a [trailing] icon). At least `tap-target` high.
class AppPickerRow extends StatelessWidget {
  const AppPickerRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        builder: (BuildContext context, AppPressState state) => Container(
          constraints: const BoxConstraints(minHeight: AppSizing.field),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.space3),
              ],
              Expanded(child: Text(label, style: context.textStyles.label)),
              if (selected)
                Icon(Icons.check, size: AppSizing.icon, color: c.accentText)
              else if (trailing != null)
                Icon(trailing, size: AppSizing.icon, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
