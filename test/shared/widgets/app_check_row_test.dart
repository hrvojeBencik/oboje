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
