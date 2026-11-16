import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_skeleton.dart';

import 'theme_harness.dart';

BoxDecoration _block(WidgetTester tester) =>
    tester
            .widget<Container>(find.byKey(const Key('appSkeletonBlock')).first)
            .decoration!
        as BoxDecoration;

void main() {
  testBothThemes('shimmer sweeps surface-alt / line; radius-xs', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppSkeleton(width: 120, height: 14),
      brightness: brightness,
    );
    await tester.pump();
    final LinearGradient g1 = _block(tester).gradient! as LinearGradient;
    expect(g1.colors, <Color>[c.surfaceAlt, c.line, c.surfaceAlt]);
    expect(_block(tester).borderRadius, BorderRadius.circular(8));
    expect(tester.getSize(find.byType(AppSkeleton)), const Size(120, 14));

    await tester.pump(AppSkeleton.period ~/ 4);
    final LinearGradient g2 = _block(tester).gradient! as LinearGradient;
    expect(g2.begin, isNot(g1.begin));
  });

  testBothThemes('reduce motion: a still surface-alt block', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppSkeletonList(),
      brightness: brightness,
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
    expect(_block(tester).gradient, isNull);
    expect(_block(tester).color, c.surfaceAlt);
    expect(find.byKey(const Key('appSkeletonBlock')), findsNWidgets(12));
  });
}
