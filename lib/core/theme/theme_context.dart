import 'package:flutter/material.dart';

import 'app_color_tokens.dart';
import 'app_typography.dart';

/// The token styles from [AppTypography], coloured for one theme: every
/// style in [AppColorTokens.text] except [caption], which is
/// [AppColorTokens.textMuted] (its token usage is secondary text).
///
/// Read it with `context.textStyles`.
@immutable
class AppTextStyleSet {
  const AppTextStyleSet(this.colors);

  final AppColorTokens colors;

  TextStyle get amountXl => AppTypography.amountXl.copyWith(color: colors.text);
  TextStyle get display => AppTypography.display.copyWith(color: colors.text);
  TextStyle get title => AppTypography.title.copyWith(color: colors.text);
  TextStyle get heading => AppTypography.heading.copyWith(color: colors.text);
  TextStyle get bodyLg => AppTypography.bodyLg.copyWith(color: colors.text);
  TextStyle get body => AppTypography.body.copyWith(color: colors.text);
  TextStyle get label => AppTypography.label.copyWith(color: colors.text);
  TextStyle get caption =>
      AppTypography.caption.copyWith(color: colors.textMuted);
  TextStyle get overline =>
      AppTypography.overline.copyWith(color: colors.textMuted);
  TextStyle get numpad => AppTypography.numpad.copyWith(color: colors.text);

  /// See [AppTypography.amount].
  TextStyle amount(double size) =>
      AppTypography.amount(size).copyWith(color: colors.text);
}

/// Theme lookups for widgets.
extension AppThemeContext on BuildContext {
  /// The colour tokens of the current theme. Falls back to the tokens for
  /// the theme's brightness when it does not carry them (a bare
  /// `MaterialApp` in a test).
  AppColorTokens get colors {
    final ThemeData theme = Theme.of(this);
    return theme.extension<AppColorTokens>() ??
        AppColorTokens.of(theme.brightness);
  }

  /// The type tokens, coloured for the current theme.
  AppTextStyleSet get textStyles => AppTextStyleSet(colors);
}
