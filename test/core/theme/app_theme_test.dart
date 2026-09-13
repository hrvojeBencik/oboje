import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_colors.dart';
import 'package:twogether_app/core/theme/app_text_styles.dart';
import 'package:twogether_app/core/theme/app_theme.dart';

void main() {
  group('AppTheme.light', () {
    test('uses the app background color for the scaffold', () {
      expect(AppTheme.light.scaffoldBackgroundColor, AppColors.background);
    });

    test('uses the accent color as the primary color', () {
      expect(AppTheme.light.colorScheme.primary, AppColors.accent);
    });

    test('maps heading text style to titleMedium at 18pt', () {
      expect(AppTheme.light.textTheme.titleMedium!.fontSize, 18);
    });

    test('uses the bundled Sora font for headings', () {
      expect(AppTheme.light.textTheme.titleMedium!.fontFamily, 'Sora');
      expect(AppTheme.light.textTheme.displaySmall!.fontFamily, 'Sora');
      expect(AppTheme.light.textTheme.headlineSmall!.fontFamily, 'Sora');
    });

    test('uses the bundled Plus Jakarta Sans font for body copy', () {
      expect(AppTheme.light.textTheme.bodyLarge!.fontFamily, 'PlusJakartaSans');
      expect(
        AppTheme.light.textTheme.labelLarge!.fontFamily,
        'PlusJakartaSans',
      );
      expect(AppTheme.light.textTheme.bodySmall!.fontFamily, 'PlusJakartaSans');
    });
  });

  group('AppTextStyles', () {
    test('exposes the Sora family for heading-derived styles', () {
      expect(AppTextStyles.display.fontFamily, AppFonts.heading);
      expect(AppTextStyles.title.fontFamily, AppFonts.heading);
      expect(AppTextStyles.heading.fontFamily, AppFonts.heading);
      expect(AppTextStyles.amount(20).fontFamily, AppFonts.heading);
    });

    test('exposes the Plus Jakarta Sans family for body-derived styles', () {
      expect(AppTextStyles.body.fontFamily, AppFonts.body);
      expect(AppTextStyles.label.fontFamily, AppFonts.body);
      expect(AppTextStyles.caption.fontFamily, AppFonts.body);
      expect(AppTextStyles.button.fontFamily, AppFonts.body);
    });
  });
}
