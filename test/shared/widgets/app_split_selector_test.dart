import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_chip.dart';
import 'package:twogether_app/shared/widgets/app_split_selector.dart';

import 'theme_harness.dart';

Widget _selector({
  required int bps,
  SplitPayer paidBy = SplitPayer.me,
  int amount = 12000,
  ValueChanged<int>? onChanged,
}) => StatefulBuilder(
  builder: (BuildContext context, StateSetter setState) {
    int value = bps;
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setInner) => AppSplitSelector(
        myName: 'Mia',
        partnerName: 'Luka',
        amount: amount,
        currency: 'EUR',
        paidBy: paidBy,
        myShareBps: value,
        onChanged: (int v) {
          setInner(() => value = v);
          onChanged?.call(v);
        },
      ),
    );
  },
);

bool _selected(WidgetTester tester, String label) =>
    tester.widget<AppChip>(find.widgetWithText(AppChip, label)).selected;

Color _resultColor(WidgetTester tester, String text) =>
    DefaultTextStyle.of(tester.element(find.text(text))).style.color!;

void main() {
  testBothThemes('50/50 is selected by default and the result says who owes', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      _selector(bps: 5000),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(_selected(tester, '50 / 50'), isTrue);
    expect(_selected(tester, 'Custom'), isFalse);
    expect(find.text('Luka owes you € 60,00'), findsOneWidget);
    expect(_resultColor(tester, 'Luka owes you € 60,00'), c.positive);
    expect(find.byType(Slider), findsNothing);
  });

  testBothThemes('Just me and For partner results', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int? last;
    final AppColorTokens c = await pumpThemed(
      tester,
      _selector(bps: 5000, onChanged: (int v) => last = v),
      brightness: brightness,
    );
    await tester.tap(find.text('Just me'));
    await tester.pumpAndSettle();
    expect(last, 10000);
    expect(find.text('No one owes anything'), findsOneWidget);
    expect(_resultColor(tester, 'No one owes anything'), c.textMuted);

    await tester.tap(find.text('For Luka'));
    await tester.pumpAndSettle();
    expect(last, 0);
    expect(_selected(tester, 'For Luka'), isTrue);
    expect(find.text('Luka owes you € 120,00'), findsOneWidget);
  });

  testBothThemes('partner paid: the user owes their share', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      _selector(bps: 5000, paidBy: SplitPayer.partner),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.text('You owe Luka € 60,00'), findsOneWidget);
    expect(_resultColor(tester, 'You owe Luka € 60,00'), c.negative);
  });

  testBothThemes('Custom shows a two-colour slider with both shares', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int? last;
    final AppColorTokens c = await pumpThemed(
      tester,
      _selector(bps: 6000, onChanged: (int v) => last = v),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(_selected(tester, 'Custom'), isTrue);
    expect(_selected(tester, '50 / 50'), isFalse);
    // 60 / 40 of 120,00: Luka owes the 40% share, 48,00.
    expect(find.text('Luka owes you € 48,00'), findsOneWidget);
    expect(find.text('Mia 60% · € 72,00'), findsOneWidget);
    expect(find.text('Luka 40% · € 48,00'), findsOneWidget);

    final Slider slider = tester.widget(find.byType(Slider));
    expect(slider.divisions, 20);
    expect(slider.value, 60);
    final SliderThemeData theme = SliderTheme.of(
      tester.element(find.byType(Slider)),
    );
    expect(theme.activeTrackColor, c.me);
    expect(theme.inactiveTrackColor, c.partner);

    // Drag the handle left by about a quarter of the track: 5% steps.
    await tester.drag(find.byType(Slider), const Offset(-60, 0));
    await tester.pumpAndSettle();
    expect(last, isNotNull);
    expect(last! % 500, 0);
    expect(last, lessThan(6000));
  });

  testBothThemes('tapping Custom reveals the slider at the current value', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(tester, _selector(bps: 5000), brightness: brightness);
    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    expect(_selected(tester, 'Custom'), isTrue);
    expect(_selected(tester, '50 / 50'), isFalse);
  });

  testBothThemes('joint hides the options and changes nothing', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      _selector(bps: 5000, paidBy: SplitPayer.joint),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppChip), findsNothing);
    expect(find.text('No one owes anything'), findsOneWidget);
  });

  testBothThemes('odd cents: the payer takes the remainder', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      _selector(bps: 5000, amount: 10001),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.text('Luka owes you € 50,00'), findsOneWidget);
  });
}
