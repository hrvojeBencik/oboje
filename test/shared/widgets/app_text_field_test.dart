import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_text_field.dart';

import 'theme_harness.dart';

BoxDecoration _box(WidgetTester tester) {
  final AnimatedContainer box = tester.widget(
    find.byKey(const Key('appTextFieldBox')),
  );
  return box.decoration! as BoxDecoration;
}

void main() {
  testBothThemes('48 high surface field; focus adds the accent-text outline', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppTextField(hint: 'Add a note', label: 'Note'),
      brightness: brightness,
    );

    expect(tester.getSize(find.byKey(const Key('appTextFieldBox'))).height, 48);
    expect(_box(tester).color, c.surface);
    expect(_box(tester).borderRadius, BorderRadius.circular(12));
    expect(_box(tester).border, Border.all(color: c.line));
    expect(_box(tester).boxShadow!.single.color.a, 0);
    expect(find.text('Note'), findsOneWidget);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(_box(tester).boxShadow!.single.color, c.accentText);
    expect(_box(tester).boxShadow!.single.spreadRadius, 2);
  });

  testBothThemes('error shows a negative outline and the message', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppTextField(
        label: 'Email',
        errorText: 'Enter a full email address, like name@example.com',
      ),
      brightness: brightness,
    );

    expect(_box(tester).boxShadow!.single.color, c.negative);
    final Text message = tester.widget(
      find.text('Enter a full email address, like name@example.com'),
    );
    expect(message.style!.color, c.negative);
  });

  testWidgets('typing reaches onChanged', (WidgetTester tester) async {
    String? value;
    await pumpThemed(
      tester,
      AppTextField(onChanged: (String v) => value = v),
      brightness: Brightness.dark,
    );
    await tester.enterText(find.byType(TextField), 'Oat milk');
    expect(value, 'Oat milk');
  });
}
