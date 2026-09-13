import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_text_styles.dart';

void main() {
  group('Bundled fonts render without throwing', () {
    for (final String family in <String>[AppFonts.heading, AppFonts.body]) {
      for (final FontWeight weight in <FontWeight>[
        FontWeight.w400,
        FontWeight.w600,
        FontWeight.w700,
      ]) {
        testWidgets('$family renders at weight $weight', (
          WidgetTester tester,
        ) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Text(
                'Twogether',
                style: TextStyle(fontFamily: family, fontWeight: weight),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(find.text('Twogether'), findsOneWidget);
        });
      }
    }
  });
}
