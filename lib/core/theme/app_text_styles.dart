// The deprecated AppColors values are the light defaults these styles
// carried before; that is the point of this compatibility layer.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// The old font family names. Both now point at the one family.
@Deprecated('Use AppTypography.fontFamily')
abstract final class AppFonts {
  @Deprecated('Use AppTypography.fontFamily')
  static const String heading = AppTypography.fontFamily;
  @Deprecated('Use AppTypography.fontFamily')
  static const String body = AppTypography.fontFamily;
}

/// The old text style names, kept so code written against them still
/// compiles. Each maps to the nearest token style in [AppTypography],
/// coloured with the **light** theme's text colours because a static
/// style cannot follow the theme.
///
/// Do not use these in widgets: read `context.textStyles.<token>` (see
/// `theme_context.dart`) so the colour follows dark and light.
@Deprecated(
  'Use context.textStyles (or AppTypography) so text follows the theme',
)
abstract final class AppTextStyles {
  @Deprecated('Use context.textStyles.display')
  static TextStyle get display =>
      AppTypography.display.copyWith(color: AppColors.textPrimary);

  @Deprecated('Use context.textStyles.title')
  static TextStyle get title =>
      AppTypography.title.copyWith(color: AppColors.textPrimary);

  @Deprecated('Use context.textStyles.heading')
  static TextStyle get heading =>
      AppTypography.heading.copyWith(color: AppColors.textPrimary);

  @Deprecated('Use context.textStyles.amount(size)')
  static TextStyle amount(double size) =>
      AppTypography.amount(size).copyWith(color: AppColors.textPrimary);

  @Deprecated('Use context.textStyles.body')
  static TextStyle get body =>
      AppTypography.body.copyWith(color: AppColors.textPrimary);

  @Deprecated('Use context.textStyles.label')
  static TextStyle get label =>
      AppTypography.label.copyWith(color: AppColors.textPrimary);

  @Deprecated('Use context.textStyles.caption')
  static TextStyle get caption =>
      AppTypography.caption.copyWith(color: AppColors.textMuted);

  /// Buttons use `label` in the new system.
  @Deprecated('Use context.textStyles.label')
  static TextStyle get button =>
      AppTypography.label.copyWith(color: AppColors.textPrimary);
}
