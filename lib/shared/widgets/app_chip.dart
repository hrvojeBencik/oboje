import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Pill-shaped filter/tag control matching `.chip` / `.chip-on`.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final Color background = selected
        ? context.colors.accent
        : context.colors.surfaceAlt;
    final Color foreground = selected
        ? context.colors.onAccent
        : context.colors.text;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
        onTap: onTap,
        child: Container(
          height: AppSizing.buttonSmall,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: AppSpacing.space2),
              ],
              Text(
                label,
                style: context.textStyles.label.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
