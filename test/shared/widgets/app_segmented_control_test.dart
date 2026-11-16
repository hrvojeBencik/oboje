import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_segmented_control.dart';

import 'theme_harness.dart';

class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int index = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: AppSegmentedControl(
      segments: const <String>['Transactions', 'Funds'],
      selectedIndex: index,
      onChanged: (int i) => setState(() => index = i),
    ),
  );
}

void main() {
  testWidgets('tapping the second segment calls onChanged(1)', (
    WidgetTester tester,
  ) async {
    int? selected;
    await pumpThemed(
      tester,
      AppSegmentedControl(
        segments: const <String>['Transactions', 'Funds'],
        selectedIndex: 0,
        onChanged: (int index) => selected = index,
      ),
      brightness: Brightness.light,
    );

    await tester.tap(find.text('Funds'));
    await tester.pump();

    expect(selected, 1);
  });

  testBothThemes('pill track and thumb with token colours; thumb slides', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const _Harness(),
      brightness: brightness,
    );

    final Container track = tester.widget(
      find
          .descendant(
            of: find.byType(AppSegmentedControl),
            matching: find.byType(Container),
          )
          .first,
    );
    final BoxDecoration trackDecoration = track.decoration! as BoxDecoration;
    expect(trackDecoration.color, c.surfaceAlt);
    expect(
      trackDecoration.borderRadius,
      BorderRadius.circular(AppRadius.radiusPill),
    );
    expect(tester.getSize(find.byType(AppSegmentedControl)).height, 44);

    final Finder thumb = find.byKey(const Key('appSegmentedThumb'));
    final DecoratedBox thumbBox = tester.widget(
      find.descendant(of: thumb, matching: find.byType(DecoratedBox)),
    );
    expect((thumbBox.decoration as BoxDecoration).color, c.surface);

    Text label(String s) => tester.widget<Text>(find.text(s));
    final double startLeft = tester.getTopLeft(thumb).dx;
    expect(
      DefaultTextStyle.of(tester.element(find.text('Funds'))).style.color,
      c.textMuted,
    );
    expect(label('Funds').data, 'Funds');

    await tester.tap(find.text('Funds'));
    await tester.pump();
    await tester.pump(AppMotion.durationBase ~/ 2);
    final double midLeft = tester.getTopLeft(thumb).dx;
    expect(midLeft, greaterThan(startLeft));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(thumb).dx, greaterThan(midLeft));
    expect(
      DefaultTextStyle.of(tester.element(find.text('Funds'))).style.color,
      c.text,
    );
  });
}
