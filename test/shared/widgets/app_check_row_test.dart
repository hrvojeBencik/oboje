import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_check_row.dart';

void main() {
  testWidgets('tapping the row toggles via onChanged(true)', (
    WidgetTester tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppCheckRow(
            text: 'Olive oil',
            checked: false,
            onChanged: (bool value) => result = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Olive oil'));
    await tester.pump();

    expect(result, isTrue);
  });

  testWidgets(
    'tapping the text calls onTextTap instead of toggling when provided',
    (WidgetTester tester) async {
      bool toggled = false;
      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppCheckRow(
              text: 'Tiles',
              checked: false,
              onChanged: (_) => toggled = true,
              onTextTap: () => tapped = 'Tiles',
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tiles'));
      await tester.pump();

      expect(tapped, 'Tiles');
      expect(toggled, isFalse);

      await tester.tap(find.byKey(const Key('appCheckRowCheckbox')));
      await tester.pump();

      expect(toggled, isTrue);
    },
  );

  testWidgets('checked text has a strikethrough decoration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppCheckRow(text: 'Tomatoes', checked: true, onChanged: (_) {}),
        ),
      ),
    );

    final AnimatedDefaultTextStyle styled = tester.widget(
      find
          .ancestor(
            of: find.text('Tomatoes'),
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    );

    expect(styled.style.decoration, TextDecoration.lineThrough);
  });
}
