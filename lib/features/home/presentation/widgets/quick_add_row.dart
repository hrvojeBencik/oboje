import 'package:flutter/material.dart';

import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// One tappable row of the quick-add sheet: a 44px rounded icon tile, a
/// label and a hint. Tapping calls [onTap] (defaulting to just popping
/// the sheet) unless [enabled] is `false`, in which case the row is
/// dimmed and inert — used for the not-yet-built Expense/Event shortcuts.
class QuickAddRow extends StatelessWidget {
  const QuickAddRow({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.label,
    required this.hint,
    this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String label;
  final String hint;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: enabled ? (onTap ?? () => Navigator.of(context).pop()) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSizes.s12,
            horizontal: AppSizes.s4,
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.tapTarget,
                height: AppSizes.tapTarget,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(icon, color: iconColor, size: AppSizes.iconMd),
              ),
              const SizedBox(width: AppSizes.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: AppTextStyles.label),
                    Text(hint, style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
