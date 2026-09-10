import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// Visual treatment for [AppButton]; see `_boilerplate.html` `.btn-*`.
enum AppButtonVariant { primary, finance, secondary, ghost, danger }

class _Palette {
  const _Palette(this.background, this.foreground);
  final Color background;
  final Color foreground;
}

_Palette _paletteFor(AppButtonVariant variant) {
  return switch (variant) {
    AppButtonVariant.primary => const _Palette(
      AppColors.accent,
      AppColors.onAccent,
    ),
    AppButtonVariant.finance => const _Palette(
      AppColors.finance,
      AppColors.onAccent,
    ),
    AppButtonVariant.secondary => const _Palette(
      AppColors.surfaceAlt,
      AppColors.textPrimary,
    ),
    AppButtonVariant.ghost => const _Palette(
      AppColors.transparent,
      AppColors.textPrimary,
    ),
    AppButtonVariant.danger => const _Palette(
      AppColors.dangerSoft,
      AppColors.danger,
    ),
  };
}

/// Primary call-to-action control. Matches `.btn` / `.btn-*` in the design
/// canvas: height 52, radius 12, `AppTextStyles.button` label.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final _Palette palette = _paletteFor(variant);
    final bool disabled = onPressed == null;

    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: SizedBox(
        width: expand ? double.infinity : null,
        height: AppSizes.controlHeight,
        child: Material(
          color: palette.background,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: AppSizes.s8),
                  ],
                  Text(
                    label,
                    style: AppTextStyles.button.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
