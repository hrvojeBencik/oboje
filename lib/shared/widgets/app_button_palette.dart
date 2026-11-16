part of 'app_button.dart';

class _Palette {
  const _Palette(this.background, this.pressed, this.foreground);
  final Color background;
  final Color pressed;
  final Color foreground;
}

/// Button README / preview: each variant's fill, pressed fill and label
/// colour. Disabled buttons of every variant are `surface-alt` with
/// `text-muted` (see [AppButton]).
_Palette _paletteFor(AppButtonVariant variant, AppColorTokens colors) {
  return switch (variant) {
    AppButtonVariant.primary || AppButtonVariant.finance => _Palette(
      colors.accent,
      colors.accentPressed,
      colors.onAccent,
    ),
    AppButtonVariant.secondary => _Palette(
      colors.surfaceAlt,
      colors.line,
      colors.text,
    ),
    AppButtonVariant.ghost => _Palette(
      Colors.transparent,
      colors.accentSoft,
      colors.accentText,
    ),
    AppButtonVariant.danger => _Palette(
      colors.negativeSoft,
      colors.negativeSoft,
      colors.negative,
    ),
    // Not in the spec: the inverted sign-in button (`text` fill, `bg`
    // label), readable in both themes; pressed dims to `text-muted`.
    AppButtonVariant.dark => _Palette(colors.text, colors.textMuted, colors.bg),
    // BalanceHero README: the pill on the `hero` surface, `on-hero` fill
    // with a `hero` label.
    AppButtonVariant.inverted => _Palette(
      colors.onHero,
      colors.onHero.withValues(alpha: 0.85),
      colors.hero,
    ),
  };
}

/// Button README: large 52 (label 16), default 44 (label 14), small 36
/// (label 13); side padding `space-5`, or `space-4` when small.
({double height, double fontSize, double padding}) _metricsFor(
  AppButtonSize size,
) {
  return switch (size) {
    AppButtonSize.large => (
      height: AppSizing.buttonLarge,
      fontSize: 16,
      padding: AppSpacing.space5,
    ),
    AppButtonSize.medium => (
      height: AppSizing.tapTarget,
      fontSize: 14,
      padding: AppSpacing.space5,
    ),
    AppButtonSize.small => (
      height: AppSizing.buttonSmall,
      fontSize: 13,
      padding: AppSpacing.space4,
    ),
  };
}
