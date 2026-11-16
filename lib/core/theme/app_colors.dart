import 'package:flutter/material.dart';

/// The old "Nordic Cozy" colour names, kept so code written against them
/// still compiles. Each now holds the nearest Cobalt token's **light**
/// value, because a constant cannot follow the theme
/// (`test/core/theme/legacy_theme_api_test.dart` checks the values).
///
/// Do not use these in widgets: read `context.colors.<token>` (see
/// `theme_context.dart`) so the colour follows dark and light.
@Deprecated('Use context.colors (AppColorTokens) so colours follow the theme')
abstract final class AppColors {
  @Deprecated('Use context.colors.bg')
  static const Color background = Color(0xFFF3F5FA);
  @Deprecated('Use context.colors.surface')
  static const Color surface = Color(0xFFFFFFFF);
  @Deprecated('Use context.colors.surfaceAlt')
  static const Color surfaceAlt = Color(0xFFE7EBF4);
  @Deprecated('Use context.colors.text')
  static const Color textPrimary = Color(0xFF0A0F1F);
  @Deprecated('Use context.colors.textMuted')
  static const Color textMuted = Color(0xFF5F6B85);
  @Deprecated('Use context.colors.line')
  static const Color border = Color(0xFFDCE1EC);

  /// The old green "finance" colour was used for fills, links and income
  /// alike; the new system splits those meanings. Maps to `accent`.
  @Deprecated(
    'Use context.colors.accent for fills, context.colors.accentText for '
    'text and icons, or context.colors.positive for income',
  )
  static const Color finance = Color(0xFF1F4BFF);

  /// Maps to `accent-soft`.
  @Deprecated(
    'Use context.colors.accentSoft, or context.colors.positiveSoft for '
    'success backgrounds',
  )
  static const Color financeSoft = Color(0xFFE6ECFF);
  @Deprecated('Use context.colors.accent')
  static const Color accent = Color(0xFF1F4BFF);
  @Deprecated('Use context.colors.accentSoft')
  static const Color accentSoft = Color(0xFFE6ECFF);
  @Deprecated('Use context.colors.accentText')
  static const Color accentText = Color(0xFF1F4BFF);
  @Deprecated('Use context.colors.negative')
  static const Color danger = Color(0xFFD4353B);
  @Deprecated('Use context.colors.negativeSoft')
  static const Color dangerSoft = Color(0xFFFCE8E8);
  @Deprecated('Use context.colors.onAccent')
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Transparent: cards carry no shadow in the new system.
  @Deprecated(
    'Cards carry no shadow; floating elements use '
    'context.colors.shadowFloat',
  )
  static const Color shadow = Color(0x00000000);
  @Deprecated('Use Colors.transparent')
  static const Color transparent = Color(0x00000000);
}
