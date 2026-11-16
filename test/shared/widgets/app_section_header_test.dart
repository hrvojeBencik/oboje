import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_section_header.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('overline label in muted, accent-text action with 44 area', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int taps = 0;
    final AppColorTokens c = await pumpThemed(
      tester,
      AppSectionHeader(
        title: 'This week',
        actionLabel: 'See all',
        onAction: () => taps++,
      ),
      brightness: brightness,
    );
    final Text label = tester.widget(find.text('THIS WEEK'));
    expect(label.style!.fontSize, 11);
    expect(label.style!.color, c.textMuted);
    expect(
      tester.widget<Text>(find.text('See all')).style!.color,
      c.accentText,
    );
    expect(tester.getSize(find.byType(AppSectionHeader)).height, 44);
    await tester.tap(find.text('See all'));
    expect(taps, 1);

    await pumpThemed(
      tester,
      const AppSectionHeader(
        title: 'Lists',
        style: AppSectionHeaderStyle.heading,
        count: '4 open',
      ),
      brightness: brightness,
    );
    expect(tester.widget<Text>(find.text('Lists')).style!.fontSize, 18);
    expect(tester.widget<Text>(find.text('Lists')).style!.color, c.text);
    expect(tester.widget<Text>(find.text('4 open')).style!.color, c.textMuted);
  });
}
