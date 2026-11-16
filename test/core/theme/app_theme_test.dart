import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme.dart';

void main() {
  final Map<String, (ThemeData, AppColorTokens, Brightness)> themes =
      <String, (ThemeData, AppColorTokens, Brightness)>{
        'dark': (AppTheme.dark, AppColorTokens.dark, Brightness.dark),
        'light': (AppTheme.light, AppColorTokens.light, Brightness.light),
      };

  for (final MapEntry<String, (ThemeData, AppColorTokens, Brightness)> e
      in themes.entries) {
    final (ThemeData theme, AppColorTokens c, Brightness brightness) = e.value;

    group('AppTheme.${e.key}', () {
      test('carries its colour tokens as an extension', () {
        expect(theme.extension<AppColorTokens>(), same(c));
        expect(theme.brightness, brightness);
        expect(theme.colorScheme.brightness, brightness);
      });

      test('maps the colour scheme and scaffold onto the tokens', () {
        expect(theme.scaffoldBackgroundColor, c.bg);
        expect(theme.colorScheme.primary, c.accent);
        expect(theme.colorScheme.onPrimary, c.onAccent);
        expect(theme.colorScheme.surface, c.surface);
        expect(theme.colorScheme.onSurface, c.text);
        expect(theme.colorScheme.onSurfaceVariant, c.textMuted);
        expect(theme.colorScheme.error, c.negative);
        expect(theme.colorScheme.outline, c.line);
        expect(theme.dividerTheme.color, c.line);
        expect(theme.appBarTheme.backgroundColor, c.bg);
      });

      test('uses Schibsted Grotesk for every text style', () {
        final TextTheme t = theme.textTheme;
        for (final TextStyle? style in <TextStyle?>[
          t.displayLarge,
          t.displaySmall,
          t.headlineSmall,
          t.titleLarge,
          t.titleMedium,
          t.bodyLarge,
          t.bodyMedium,
          t.bodySmall,
          t.labelLarge,
          t.labelSmall,
        ]) {
          expect(style!.fontFamily, AppTypography.fontFamily);
        }
        expect(t.bodyMedium!.fontSize, AppTypography.body.fontSize);
        expect(t.bodyMedium!.color, c.text);
        expect(t.bodySmall!.color, c.textMuted);
      });

      test('controls are pills; sheets have radius-xl tops', () {
        expect(
          theme.filledButtonTheme.style!.shape!.resolve(<WidgetState>{}),
          isA<StadiumBorder>(),
        );
        expect(
          theme.textButtonTheme.style!.foregroundColor!.resolve(
            <WidgetState>{},
          ),
          c.accentText,
        );
        expect(theme.chipTheme.shape, isA<StadiumBorder>());
        expect(
          theme.bottomSheetTheme.shape,
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.radiusXl),
            ),
          ),
        );
        expect(theme.bottomSheetTheme.modalBarrierColor, c.scrim);
      });

      test('the snack bar is an inverted surface', () {
        expect(theme.snackBarTheme.backgroundColor, c.text);
        expect(theme.snackBarTheme.contentTextStyle!.color, c.bg);
      });
    });
  }
}
