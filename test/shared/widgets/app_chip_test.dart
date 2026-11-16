import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_chip.dart';

import 'theme_harness.dart';

BoxDecoration _pill(WidgetTester tester) {
  final AnimatedContainer box = tester.widget(
    find.descendant(
      of: find.byType(AppChip),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return box.decoration! as BoxDecoration;
}

void main() {
  testBothThemes('unselected and selected colours, 36 pill in 44 area', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    AppColorTokens c = await pumpThemed(
      tester,
      AppChip(label: 'Home', onTap: () {}),
      brightness: brightness,
    );
    expect(_pill(tester).color, c.surfaceAlt);
    expect(_pill(tester).borderRadius, BorderRadius.circular(999));
    expect(tester.getSize(find.byType(AppChip)).height, 44);
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(AppChip),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .height,
      36,
    );

    c = await pumpThemed(
      tester,
      AppChip(label: 'Groceries', selected: true, onTap: () {}),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(_pill(tester).color, c.accent);
    expect(
      DefaultTextStyle.of(tester.element(find.text('Groceries'))).style.color,
      c.onAccent,
    );
  });

  testBothThemes('a press scales the chip to 0.96 and fires onTap', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int taps = 0;
    await pumpThemed(
      tester,
      AppChip(label: 'Bills', onTap: () => taps++),
      brightness: brightness,
    );
    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.text('Bills')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.96,
    );
    await g.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
