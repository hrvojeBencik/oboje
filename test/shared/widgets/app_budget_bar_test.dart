import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_budget_bar.dart';

import 'theme_harness.dart';

Color _fillColor(WidgetTester tester, String key) {
  final DecoratedBox box = tester.widget(
    find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(DecoratedBox),
    ),
  );
  return (box.decoration as BoxDecoration).color!;
}

double _factor(WidgetTester tester, String key) =>
    tester.widget<FractionallySizedBox>(find.byKey(Key(key))).widthFactor!;

void main() {
  testBothThemes('within budget: accent fills, remaining line', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppBudgetBar(
        budget: 300000,
        planned: 210000,
        spent: 124000,
        currency: 'EUR',
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(_fillColor(tester, 'appBudgetSpentFill'), c.accent);
    expect(
      _fillColor(tester, 'appBudgetPlannedFill'),
      c.accent.withValues(alpha: 0.28),
    );
    expect(_factor(tester, 'appBudgetSpentFill'), closeTo(124 / 300, 1e-6));
    expect(_factor(tester, 'appBudgetPlannedFill'), closeTo(0.7, 1e-6));
    expect(find.text('€900,00 left'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Budget €3.000,00')), findsOneWidget);
  });

  testBothThemes('over budget: negative fill, full track, overage in words', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      const AppBudgetBar(
        budget: 300000,
        planned: 318000,
        spent: 100000,
        currency: 'EUR',
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(_fillColor(tester, 'appBudgetSpentFill'), c.negative);
    expect(_factor(tester, 'appBudgetPlannedFill'), 1);
    final Text status = tester.widget(find.byKey(const Key('appBudgetStatus')));
    expect(status.data, '€180,00 over budget');
    expect(status.style!.color, c.negative);
  });

  testWidgets('compact shows "spent of budget" and no status line', (
    WidgetTester tester,
  ) async {
    await pumpThemed(
      tester,
      const AppBudgetBar(
        budget: 50000,
        planned: 20000,
        spent: 10000,
        currency: 'EUR',
        compact: true,
      ),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    expect(find.text('€100,00 of €500,00'), findsOneWidget);
    expect(find.byKey(const Key('appBudgetStatus')), findsNothing);
  });

  testWidgets('fill animates to a new value, jumps with reduced motion', (
    WidgetTester tester,
  ) async {
    Widget bar(int spent) => AppBudgetBar(
      budget: 10000,
      planned: 10000,
      spent: spent,
      currency: 'EUR',
    );
    await pumpThemed(tester, bar(2000), brightness: Brightness.light);
    await tester.pumpAndSettle();
    await pumpThemed(tester, bar(8000), brightness: Brightness.light);
    await tester.pump(const Duration(milliseconds: 50));
    final double mid = _factor(tester, 'appBudgetSpentFill');
    expect(mid, greaterThan(0.2));
    expect(mid, lessThan(0.8));
    await tester.pumpAndSettle();
    expect(_factor(tester, 'appBudgetSpentFill'), closeTo(0.8, 1e-6));

    await pumpThemed(
      tester,
      bar(1000),
      brightness: Brightness.light,
      disableAnimations: true,
    );
    await tester.pump();
    await tester.pump();
    expect(_factor(tester, 'appBudgetSpentFill'), closeTo(0.1, 1e-6));
  });
}
