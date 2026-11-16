// This test checks the deprecated compatibility layer on purpose.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_colors.dart';
import 'package:twogether_app/core/theme/app_sizes.dart';
import 'package:twogether_app/core/theme/app_text_styles.dart';
import 'package:twogether_app/core/theme/theme.dart';

void main() {
  test('old colour names hold the light value of their new token', () {
    const AppColorTokens c = AppColorTokens.light;
    expect(AppColors.background, c.bg);
    expect(AppColors.surface, c.surface);
    expect(AppColors.surfaceAlt, c.surfaceAlt);
    expect(AppColors.textPrimary, c.text);
    expect(AppColors.textMuted, c.textMuted);
    expect(AppColors.border, c.line);
    expect(AppColors.finance, c.accent);
    expect(AppColors.financeSoft, c.accentSoft);
    expect(AppColors.accent, c.accent);
    expect(AppColors.accentSoft, c.accentSoft);
    expect(AppColors.accentText, c.accentText);
    expect(AppColors.danger, c.negative);
    expect(AppColors.dangerSoft, c.negativeSoft);
    expect(AppColors.onAccent, c.onAccent);
  });

  test('old text styles map onto the token styles', () {
    expect(AppFonts.heading, AppTypography.fontFamily);
    expect(AppFonts.body, AppTypography.fontFamily);
    expect(AppTextStyles.display.fontSize, AppTypography.display.fontSize);
    expect(AppTextStyles.title.fontSize, AppTypography.title.fontSize);
    expect(AppTextStyles.heading.fontSize, AppTypography.heading.fontSize);
    expect(AppTextStyles.body.fontSize, AppTypography.body.fontSize);
    expect(AppTextStyles.label.fontSize, AppTypography.label.fontSize);
    expect(AppTextStyles.button.fontSize, AppTypography.label.fontSize);
    expect(AppTextStyles.caption.color, AppColorTokens.light.textMuted);
  });

  test('old sizes map onto the scales', () {
    expect(AppSizes.s16, AppSpacing.space4);
    expect(AppSizes.radiusLg, AppRadius.radiusMd);
    expect(AppSizes.radiusXl, AppRadius.radiusXl);
    expect(AppSizes.tapTarget, AppSizing.tapTarget);
  });
}
