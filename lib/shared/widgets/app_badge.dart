import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// Fill/foreground pairing for [AppBadge]; see `.badge-finance` /
/// `.badge-accent` in the design canvas.
enum AppBadgeTone { finance, accent }

/// Small pill label matching `.badge`: height 24, radius full, caption
/// text weight 600.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.finance,
  });

  final String label;
  final AppBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final Color background = tone == AppBadgeTone.finance
        ? AppColors.financeSoft
        : AppColors.accentSoft;
    final Color foreground = tone == AppBadgeTone.finance
        ? AppColors.finance
        : AppColors.accentText;
    return Container(
      height: AppSizes.s24,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8 + 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
