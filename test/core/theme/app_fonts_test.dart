import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';

void main() {
  test('the bundled font files and their licence exist', () {
    for (final String path in <String>[
      'assets/fonts/SchibstedGrotesk-Variable.ttf',
      'assets/fonts/SchibstedGrotesk-Italic-Variable.ttf',
      'assets/fonts/OFL-SchibstedGrotesk.txt',
    ]) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  testWidgets('FontWeight drives the variable font weight axis', (
    WidgetTester tester,
  ) async {
    // Loaded under a probe name so the test measures the real font
    // rather than the test environment's default.
    final FontLoader loader = FontLoader('SchibstedGroteskProbe')
      ..addFont(
        Future<ByteData>.value(
          ByteData.sublistView(
            File(
              'assets/fonts/SchibstedGrotesk-Variable.ttf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await loader.load();

    double widthAt(FontWeight weight) {
      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: 'Groceries 1.240,50',
          style: AppTypography.body.copyWith(
            fontFamily: 'SchibstedGroteskProbe',
            fontWeight: weight,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final double width = painter.width;
      painter.dispose();
      return width;
    }

    expect(widthAt(FontWeight.w800), greaterThan(widthAt(FontWeight.w400)));
  });

  for (final FontWeight weight in <FontWeight>[
    FontWeight.w400,
    FontWeight.w600,
    FontWeight.w800,
  ]) {
    testWidgets('${AppTypography.fontFamily} renders at weight $weight', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Text(
            'Tvoje',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontWeight: weight,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Tvoje'), findsOneWidget);
    });
  }
}
