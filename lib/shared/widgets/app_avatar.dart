import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// Fill color for [AppAvatar]; see `.avatar-a` / `.avatar-b` in the canvas.
enum AppAvatarTone { accent, finance, neutral }

/// Circular initials avatar matching `.avatar`.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    this.tone = AppAvatarTone.accent,
    this.size = AppSizes.avatarMd,
  });

  final String initials;
  final AppAvatarTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color background = switch (tone) {
      AppAvatarTone.accent => AppColors.accent,
      AppAvatarTone.finance => AppColors.finance,
      AppAvatarTone.neutral => AppColors.surfaceAlt,
    };
    final Color foreground = tone == AppAvatarTone.neutral
        ? AppColors.textPrimary
        : AppColors.onAccent;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initials,
        style: AppTextStyles.label.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
