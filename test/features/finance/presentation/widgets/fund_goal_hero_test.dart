import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_goal_hero.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_goal_ring.dart';

import '../../../../shared/widgets/theme_harness.dart';
import '../../../../support/haptics_recorder.dart';

Fund _fund(int balance, {DateTime? deadline}) => Fund(
  id: 'f1',
  name: 'Lisbon',
  icon: '✈️',
  targetAmount: 300000,
  deadline: deadline,
  balance: balance,
);

FundGoalRingPainter _painter(WidgetTester tester) {
  final CustomPaint paint = tester.widget(
    find.byKey(const Key('fundGoalRingPaint')),
  );
  return paint.painter! as FundGoalRingPainter;
}

double _scale(WidgetTester tester) =>
    tester.widget<AnimatedScale>(find.byKey(const Key('goalCheck'))).scale;

void main() {
  testBothThemes('ring: empty, partial, complete and over target', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<int> balance = ValueNotifier<int>(0);
    final AppColorTokens c = await pumpThemed(
      tester,
      ValueListenableBuilder<int>(
        valueListenable: balance,
        builder: (_, int b, _) => FundGoalHero(fund: _fund(b), currency: 'EUR'),
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(_painter(tester).progress, 0);
    expect(_painter(tester).fill, c.accent);
    expect(_painter(tester).track, c.surfaceAlt);
    expect(find.text('0% · €3.000,00 to go'), findsOneWidget);
    expect(_scale(tester), 0);

    balance.value = 124000;
    await tester.pump();
    await tester.pump(AppMotion.durationSlow ~/ 2);
    final double mid = _painter(tester).progress;
    expect(mid, greaterThan(0));
    expect(mid, lessThan(124000 / 300000));
    await tester.pumpAndSettle();
    expect(_painter(tester).progress, closeTo(124000 / 300000, 1e-9));
    expect(find.text('€1.240,00 of €3.000,00'), findsOneWidget);
    expect(find.text('41% · €1.760,00 to go'), findsOneWidget);

    balance.value = 336000;
    await tester.pumpAndSettle();
    expect(_painter(tester).progress, 1);
    expect(find.text('Goal reached · 112%'), findsOneWidget);
    expect(_scale(tester), 1);
  });

  testWidgets('reduced motion jumps the ring to its value', (
    WidgetTester tester,
  ) async {
    await pumpThemed(
      tester,
      FundGoalHero(fund: _fund(150000), currency: 'EUR'),
      brightness: Brightness.light,
      disableAnimations: true,
    );
    await tester.pump();
    expect(_painter(tester).progress, 0.5);
  });

  testWidgets('shows the monthly amount needed and the target date', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime by = DateTime(now.year + 1, now.month, now.day);
    await pumpThemed(
      tester,
      FundGoalHero(
        fund: _fund(0, deadline: by),
        currency: 'EUR',
      ),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    // 300000 minor over 12 months.
    expect(find.textContaining('Save €250,00 a month'), findsOneWidget);
    expect(find.textContaining('by '), findsWidgets);
  });

  testWidgets('a passed date is said plainly', (WidgetTester tester) async {
    await pumpThemed(
      tester,
      FundGoalHero(
        fund: _fund(10, deadline: DateTime(2020)),
        currency: 'EUR',
      ),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    expect(find.text('The target date has passed'), findsOneWidget);
  });

  testWidgets('celebrates once when a deposit crosses the target', (
    WidgetTester tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    final ValueNotifier<int> balance = ValueNotifier<int>(250000);
    await pumpThemed(
      tester,
      ValueListenableBuilder<int>(
        valueListenable: balance,
        builder: (_, int b, _) => FundGoalHero(fund: _fund(b), currency: 'EUR'),
      ),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
    expect(_scale(tester), 0);

    balance.value = 300000;
    await tester.pump();
    expect(haptics, hasLength(1));
    await tester.pumpAndSettle();
    expect(_scale(tester), 1);
    expect(find.textContaining('Goal reached'), findsOneWidget);

    // Further deposits past the target stay quiet.
    balance.value = 320000;
    await tester.pumpAndSettle();
    expect(haptics, hasLength(1));

    // Dropping below and reaching it again celebrates again.
    balance.value = 100000;
    await tester.pumpAndSettle();
    expect(_scale(tester), 0);
    balance.value = 300000;
    await tester.pumpAndSettle();
    expect(haptics, hasLength(2));
  });

  testWidgets('opening an already reached goal does not celebrate', (
    WidgetTester tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    await pumpThemed(
      tester,
      FundGoalHero(fund: _fund(300000), currency: 'EUR'),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
    expect(_scale(tester), 1);
    expect(find.textContaining('Goal reached'), findsOneWidget);
  });
}
