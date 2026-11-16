import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_large_title_header.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('accent-text back link, display title, caption subtitle', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int backs = 0;
    final AppColorTokens c = await pumpThemed(
      tester,
      AppLargeTitleHeader(
        title: 'Kitchen renovation',
        subtitle: '4 open',
        backLabel: 'Lists',
        onBack: () => backs++,
        actions: const [Icon(Icons.more_horiz)],
      ),
      brightness: brightness,
    );

    final Text title = tester.widget(find.text('Kitchen renovation'));
    expect(title.style!.fontSize, 34);
    expect(title.style!.fontWeight, FontWeight.w800);
    expect(title.style!.color, c.text);
    expect(tester.widget<Text>(find.text('Lists')).style!.color, c.accentText);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.chevron_left)).color,
      c.accentText,
    );
    expect(tester.widget<Text>(find.text('4 open')).style!.fontSize, 12);
    expect(
      tester.getSize(find.byKey(const Key('appLargeTitleBack'))).height,
      greaterThanOrEqualTo(44),
    );

    await tester.tap(find.text('Lists'));
    expect(backs, 1);
  });
}
