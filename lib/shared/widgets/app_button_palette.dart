part of 'app_button.dart';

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
    AppButtonVariant.dark => const _Palette(
      AppColors.textPrimary,
      AppColors.onAccent,
    ),
  };
}
