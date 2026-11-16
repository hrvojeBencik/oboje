import 'package:flutter/material.dart';

/// The type scale from `design-system/tokens.json`: one family, Schibsted
/// Grotesk, bundled under `assets/fonts/` (a variable font; [FontWeight]
/// drives its `wght` axis, 400 to 900).
///
/// Each style is named after its token (`amount-xl` becomes [amountXl])
/// and carries size, line height (as `height = lineHeight / fontSize`),
/// weight and letter spacing (`em * fontSize`), but no colour: use
/// `context.textStyles` (see `theme_context.dart`) for styles already
/// coloured for the current theme, or `copyWith(color: ...)` with a token.
abstract final class AppTypography {
  /// The family name registered in `pubspec.yaml`.
  static const String fontFamily = 'SchibstedGrotesk';

  /// Tabular digits, so amounts do not jump when a value changes. Only the
  /// digits are affected; commas and points keep their natural width.
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// `amount-xl`, 44/48 800, -0.04em, tabular: the amount being typed on
  /// the numpad and the hero balance.
  static const TextStyle amountXl = TextStyle(
    fontFamily: fontFamily,
    fontSize: 44,
    height: 48 / 44,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.04 * 44,
    fontFeatures: tabularFigures,
  );

  /// `display`, 34/38 800, -0.03em: screen titles in large-title headers;
  /// countdown numbers.
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    height: 38 / 34,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.03 * 34,
  );

  /// `title`, 24/28 700, -0.02em: sheet titles, card headline numbers.
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 28 / 24,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.02 * 24,
  );

  /// `heading`, 18/24 700, -0.01em: card and section headings.
  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 24 / 18,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.01 * 18,
  );

  /// `body-lg`, 17/24 400: list item text, the main line of a row.
  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 24 / 17,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// `body`, 15/22 400: default running text, descriptions, dialog copy.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 22 / 15,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
  );

  /// `label`, 14/18 600: buttons, chips, segmented controls, field labels.
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 18 / 14,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );

  /// `caption`, 12/16 500: timestamps, helper text, secondary line of a
  /// row.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w500,
  );

  /// `overline`, 11/14 600, 0.06em: section labels in capitals (TODAY,
  /// THIS WEEK). The caller upper-cases the text.
  static const TextStyle overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 14 / 11,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.06 * 11,
  );

  /// `numpad`, 26/32 600: numpad keys.
  static const TextStyle numpad = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    height: 32 / 26,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w600,
  );

  /// Every token style by its token name, for tests and tooling.
  static Map<String, TextStyle> get byTokenName => <String, TextStyle>{
    'amount-xl': amountXl,
    'display': display,
    'title': title,
    'heading': heading,
    'body-lg': bodyLg,
    'body': body,
    'label': label,
    'caption': caption,
    'overline': overline,
    'numpad': numpad,
  };

  /// Not a token: an amount at an arbitrary [size] (weight 700, tabular
  /// digits), for amounts that sit between the `amount-xl`, `display` and
  /// `title` sizes in existing screens. Prefer one of those three.
  static TextStyle amount(double size) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.02 * size,
    fontFeatures: tabularFigures,
  );
}
