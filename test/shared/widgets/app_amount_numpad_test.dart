import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_amount_numpad.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';

import 'theme_harness.dart';

BoxDecoration _key(WidgetTester tester, String label) {
  final AnimatedContainer box = tester.widget(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return box.decoration! as BoxDecoration;
}

void main() {
  testWidgets('renders 12 keys and emits digit and backspace taps', (
    WidgetTester tester,
  ) async {
    final List<String> emitted = <String>[];
    await pumpThemed(
      tester,
      AppAmountNumpad(onKey: emitted.add),
      brightness: Brightness.light,
    );

    expect(find.byType(InkWell), findsNWidgets(12));

    await tester.tap(find.text('7'));
    await tester.pump();
    expect(emitted, contains('7'));

    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(emitted, contains('backspace'));
  });

  testBothThemes('keys: 56 high surface tiles, numpad style, dip on press', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      AppAmountNumpad(onKey: (_) {}),
      brightness: brightness,
    );

    expect(_key(tester, '5').color, c.surface);
    expect(_key(tester, '5').borderRadius, BorderRadius.circular(12));
    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text('5'),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .height,
      56,
    );
    final Text five = tester.widget(find.text('5'));
    expect(five.style!.fontSize, 26);
    expect(five.style!.color, c.text);

    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.text('5')),
    );
    await tester.pumpAndSettle();
    expect(_key(tester, '5').color, c.surfaceAlt);
    final AnimatedScale scale = tester.widget(
      find.ancestor(of: find.text('5'), matching: find.byType(AnimatedScale)),
    );
    expect(scale.scale, 0.93);
    await g.up();
    await tester.pumpAndSettle();
    expect(_key(tester, '5').color, c.surface);
  });

  testBothThemes('amount text is amount-xl with tabular digits and rolls', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<String> value = ValueNotifier<String>('€42,80');
    final AppColorTokens c = await pumpThemed(
      tester,
      ValueListenableBuilder<String>(
        valueListenable: value,
        builder: (_, String v, _) => AppAmountText(v),
      ),
      brightness: brightness,
    );

    final RichText first = tester.widget(
      find
          .descendant(
            of: find.byType(AppAmountText),
            matching: find.byType(RichText),
          )
          .first,
    );
    final TextStyle style = first.text.style!;
    expect(style.fontSize, 44);
    expect(style.fontWeight, FontWeight.w800);
    expect(style.color, c.text);
    // The currency symbol keeps its natural width; digits are tabular.
    expect(style.fontFeatures, isEmpty);
    final RichText digit = tester.widget(
      find
          .descendant(
            of: find.byType(AppAmountText),
            matching: find.byType(RichText),
          )
          .at(1),
    );
    expect(
      digit.text.style!.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );

    value.value = '€42,85';
    await tester.pump();
    await tester.pump(AppMotion.durationSlow ~/ 2);
    // Mid-roll the old and the new last digit are both on screen.
    expect(find.byType(SlideTransition), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(AppAmountText),
        matching: find.byType(RichText),
      ),
      findsNWidgets(7),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppAmountText),
        matching: find.byType(RichText),
      ),
      findsNWidgets(6),
    );
  });

  testWidgets('showDecimal false leaves the decimal slot empty', (
    WidgetTester tester,
  ) async {
    await pumpThemed(
      tester,
      AppAmountNumpad(onKey: (_) {}, showDecimal: false),
      brightness: Brightness.light,
    );

    expect(find.text(','), findsNothing);
    expect(find.byType(InkWell), findsNWidgets(11));
  });

  testWidgets('holding backspace emits clear', (WidgetTester tester) async {
    final List<String> emitted = <String>[];
    await pumpThemed(
      tester,
      AppAmountNumpad(onKey: emitted.add),
      brightness: Brightness.light,
    );

    await tester.longPress(find.byIcon(Icons.backspace_outlined));
    await tester.pump();

    expect(emitted, contains('clear'));
  });

  testWidgets('every key is labelled for screen readers', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpThemed(
      tester,
      AppAmountNumpad(onKey: (_) {}),
      brightness: Brightness.light,
    );

    for (final String digit in <String>[
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', //
    ]) {
      expect(find.bySemanticsLabel(digit), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Decimal separator'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
    handle.dispose();
  });
}
