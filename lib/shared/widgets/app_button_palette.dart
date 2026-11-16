part of 'app_button.dart';

class _Palette {
  const _Palette(this.background, this.foreground);
  final Color background;
  final Color foreground;
}

_Palette _paletteFor(AppButtonVariant variant, AppColorTokens colors) {
  return switch (variant) {
    AppButtonVariant.primary => _Palette(colors.accent, colors.onAccent),
    AppButtonVariant.finance => _Palette(colors.accent, colors.onAccent),
    AppButtonVariant.secondary => _Palette(colors.surfaceAlt, colors.text),
    AppButtonVariant.ghost => _Palette(Colors.transparent, colors.text),
    AppButtonVariant.danger => _Palette(colors.negativeSoft, colors.negative),
    // Inverted: `text` fill with `bg` label, readable in both themes.
    AppButtonVariant.dark => _Palette(colors.text, colors.bg),
  };
}
