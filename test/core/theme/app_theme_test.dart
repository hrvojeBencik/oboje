import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_colors.dart';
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
  });
}
