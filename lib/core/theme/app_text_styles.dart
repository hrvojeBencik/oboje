import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font family tokens for the app's bundled typefaces.
abstract class AppFonts {
  static const String heading = 'Sora';
  static const String body = 'PlusJakartaSans';
}

/// Typography tokens. Headings use Sora, body copy uses Plus Jakarta Sans.
abstract class AppTextStyles {
  static TextStyle get display => const TextStyle(
    fontFamily: AppFonts.heading,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.32,
    color: AppColors.textPrimary,
  );

  static TextStyle get title => const TextStyle(
    fontFamily: AppFonts.heading,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.24,
    color: AppColors.textPrimary,
  );

  static TextStyle get heading => const TextStyle(
    fontFamily: AppFonts.heading,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static TextStyle amount(double size) => TextStyle(
    fontFamily: AppFonts.heading,
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle get body => const TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static TextStyle get label => const TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static TextStyle get caption => const TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  static TextStyle get button => const TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}
