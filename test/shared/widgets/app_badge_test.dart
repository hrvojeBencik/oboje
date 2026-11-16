import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_badge.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('each tone uses its token pair; pill with caption 600', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = AppColorTokens.of(brightness);
    final Map<AppBadgeTone, (Color, Color)> expected =
        <AppBadgeTone, (Color, Color)>{
          AppBadgeTone.neutral: (c.surfaceAlt, c.text),
          AppBadgeTone.success: (c.positiveSoft, c.positive),
          AppBadgeTone.problem: (c.negativeSoft, c.negative),
          AppBadgeTone.waiting: (c.surfaceAlt, c.warning),
          AppBadgeTone.linked: (c.accentSoft, c.accentText),
        };
    for (final MapEntry<AppBadgeTone, (Color, Color)> e in expected.entries) {
      await pumpThemed(
        tester,
        AppBadge(label: 'Synced', tone: e.key),
        brightness: brightness,
      );
      await tester.pumpAndSettle();
      final AnimatedContainer box = tester.widget(
        find.byType(AnimatedContainer),
      );
      final BoxDecoration d = box.decoration! as BoxDecoration;
      expect(d.color, e.value.$1, reason: '${e.key}');
      expect(d.borderRadius, BorderRadius.circular(AppRadius.radiusPill));
      final Text t = tester.widget(find.text('Synced'));
      expect(t.style!.color, e.value.$2, reason: '${e.key}');
      expect(t.style!.fontSize, 12);
      expect(t.style!.fontWeight, FontWeight.w600);
    }
    expect(tester.getSize(find.byType(AppBadge)).height, 22);
  });
}
