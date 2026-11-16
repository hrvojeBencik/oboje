import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

import 'theme_harness.dart';

BoxDecoration _decoration(WidgetTester tester) {
  final AnimatedContainer box = tester.widget(
    find.descendant(
      of: find.byType(AppButton),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return box.decoration! as BoxDecoration;
}

void main() {
  testWidgets('renders its label and fires onPressed when tapped', (
    WidgetTester tester,
  ) async {
    bool pressed = false;
    await pumpThemed(
      tester,
      AppButton(label: 'Add expense', onPressed: () => pressed = true),
      brightness: Brightness.light,
    );

    await tester.tap(find.text('Add expense'));
    await tester.pump();

    expect(pressed, isTrue);
  });

  testBothThemes('primary is an accent pill, 52 high when full width', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      AppButton(label: 'Save expense', onPressed: () {}),
      brightness: brightness,
    );

    final BoxDecoration d = _decoration(tester);
    expect(d.color, c.accent);
    expect(d.borderRadius, BorderRadius.circular(AppRadius.radiusPill));
    expect(tester.getSize(find.byType(AppButton)).height, 52);
    // Full width: the pill fills the row, not just its label.
    expect(
      tester
          .getSize(
            find.descendant(
              of: find.byType(AppButton),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .width,
      tester.getSize(find.byType(AppButton)).width,
    );
    final Text text = tester.widget(find.text('Save expense'));
    expect(text.style!.color, c.onAccent);
  });

  testBothThemes(
    'sizes: medium 44 when not expanded, small 36 in a 44 touch area',
    (WidgetTester tester, Brightness brightness) async {
      await pumpThemed(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(label: 'Settle up', onPressed: () {}, expand: false),
            AppButton(
              label: 'Add',
              onPressed: () {},
              expand: false,
              size: AppButtonSize.small,
            ),
          ],
        ),
        brightness: brightness,
      );

      expect(tester.getSize(find.byType(AppButton).first).height, 44);
      expect(tester.getSize(find.byType(AppButton).last).height, 44);
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(AppButton).last,
                matching: find.byType(AnimatedContainer),
              ),
            )
            .height,
        36,
      );
    },
  );

  testBothThemes('variant colours: secondary, ghost, danger', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = AppColorTokens.of(brightness);
    final Map<AppButtonVariant, (Color, Color)> expected =
        <AppButtonVariant, (Color, Color)>{
          AppButtonVariant.secondary: (c.surfaceAlt, c.text),
          AppButtonVariant.ghost: (Colors.transparent, c.accentText),
          AppButtonVariant.danger: (c.negativeSoft, c.negative),
        };
    for (final MapEntry<AppButtonVariant, (Color, Color)> e
        in expected.entries) {
      await pumpThemed(
        tester,
        AppButton(label: 'X', onPressed: () {}, variant: e.key),
        brightness: brightness,
      );
      expect(_decoration(tester).color, e.value.$1, reason: '${e.key}');
      final Text text = tester.widget(find.text('X'));
      expect(text.style!.color, e.value.$2, reason: '${e.key}');
    }
  });

  testBothThemes('pressing scales to 0.97 and uses the pressed fill', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      AppButton(label: 'Save', onPressed: () {}),
      brightness: brightness,
    );

    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.text('Save')),
    );
    await tester.pumpAndSettle();

    final AnimatedScale scale = tester.widget(find.byType(AnimatedScale));
    expect(scale.scale, 0.97);
    expect(_decoration(tester).color, c.accentPressed);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  testBothThemes('disabled is surface-alt with muted label and does not fire', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppButton(
        label: 'Disconnect',
        onPressed: null,
        variant: AppButtonVariant.danger,
      ),
      brightness: brightness,
    );

    expect(_decoration(tester).color, c.surfaceAlt);
    final Text text = tester.widget(find.text('Disconnect'));
    expect(text.style!.color, c.textMuted);

    await tester.startGesture(tester.getCenter(find.text('Disconnect')));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  testWidgets('reduce motion: a press does not scale', (
    WidgetTester tester,
  ) async {
    await pumpThemed(
      tester,
      AppButton(label: 'Save', onPressed: () {}),
      brightness: Brightness.dark,
      disableAnimations: true,
    );
    await tester.startGesture(tester.getCenter(find.text('Save')));
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  testWidgets('loading swaps the label for a spinner in the variant colours', (
    WidgetTester tester,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppButton(label: 'Save', onPressed: null, loading: true),
      brightness: Brightness.light,
    );

    expect(find.text('Save'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(_decoration(tester).color, c.accent);
  });
}
