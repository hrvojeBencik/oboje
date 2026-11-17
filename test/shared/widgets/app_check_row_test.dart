import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_check_row.dart';
import 'package:twogether_app/shared/widgets/app_check_row_text.dart';

import '../../support/haptics_recorder.dart';
import 'theme_harness.dart';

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

  testBothThemes('box, tick, strike and text colour follow the check-off', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<bool> checked = ValueNotifier<bool>(false);
    final AppColorTokens c = await pumpThemed(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: checked,
        builder: (_, bool v, _) =>
            AppCheckRow(text: 'Tomatoes', checked: v, onChanged: (_) {}),
      ),
      brightness: brightness,
    );

    BoxDecoration box() =>
        tester
                .widget<AnimatedContainer>(find.byKey(const Key('appCheckBox')))
                .decoration!
            as BoxDecoration;
    double strike() =>
        (tester
                    .widget<CustomPaint>(
                      find.byKey(const Key('appCheckRowStrike')),
                    )
                    .foregroundPainter!
                as AppStrikePainter)
            .progress;

    expect(
      tester.getSize(find.byKey(const Key('appCheckBox'))),
      const Size(24, 24),
    );
    expect(box().border, Border.all(color: c.textMuted, width: 2));
    expect(box().borderRadius, BorderRadius.circular(8));
    expect(strike(), 0);
    expect(
      tester.getSize(find.byType(AppCheckRow)).height,
      greaterThanOrEqualTo(56),
    );
    expect(
      tester.getSize(find.byKey(const Key('appCheckRowCheckbox'))).width,
      44,
    );
    final Text text = tester.widget(find.text('Tomatoes'));
    expect(
      DefaultTextStyle.of(tester.element(find.text('Tomatoes'))).style.fontSize,
      17,
    );
    expect(text.data, 'Tomatoes');

    checked.value = true;
    await tester.pump();
    await tester.pump(AppMotion.durationBase ~/ 2);
    expect(strike(), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(strike(), 1);
    expect(box().color, c.accent);
    expect(
      DefaultTextStyle.of(tester.element(find.text('Tomatoes'))).style.color,
      c.textMuted,
    );
  });

  testWidgets('checking an item gives one medium impact, unchecking one tick', (
    WidgetTester tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    bool checked = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) =>
                AppCheckRow(
                  text: 'Olive oil',
                  checked: checked,
                  onChanged: (bool v) => setState(() => checked = v),
                ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Olive oil'));
    await tester.pump();
    expect(haptics, <String>['HapticFeedbackType.mediumImpact']);

    haptics.clear();
    await tester.tap(find.text('Olive oil'));
    await tester.pump();
    expect(haptics, <String>['HapticFeedbackType.selectionClick']);
  });

  testWidgets('checkbox and text are vertically centred in the 56px row', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: AppCheckRow(
              key: const Key('row'),
              text: 'Kruv',
              checked: false,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );

    final Rect row = tester.getRect(find.byKey(const Key('row')));
    final Rect box = tester.getRect(find.byKey(const Key('appCheckBox')));
    final Rect text = tester.getRect(find.text('Kruv'));

    expect(row.height, 56);
    expect(box.center.dy, closeTo(row.center.dy, 0.5));
    expect(text.center.dy, closeTo(row.center.dy, 0.5));
    // Equal space above and below the content block.
    expect(box.top - row.top, closeTo(row.bottom - box.bottom, 0.5));
  });
}
