import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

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
        ? AppColors.textPrimary
        : AppColors.surfaceAlt;
    final Color foreground = selected
        ? AppColors.onAccent
        : AppColors.textPrimary;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        onTap: onTap,
        child: Container(
          height: AppSizes.chipHeight,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: AppSizes.s8)],
              Text(
                label,
                style: AppTextStyles.label.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
