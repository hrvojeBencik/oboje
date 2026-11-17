import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_card.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_goal_ring.dart';
import 'package:twogether_app/shared/widgets/app_badge.dart';
import 'package:twogether_app/shared/widgets/app_progress_bar.dart';

import '../../../../shared/widgets/theme_harness.dart';

Fund _fund(int balance, {int? target = 240000, DateTime? deadline}) => Fund(
  id: 'f1',
  name: 'Summer in Lisbon',
  icon: '✈️',
  targetAmount: target,
  deadline: deadline,
  balance: balance,
);

void main() {
  testBothThemes('a goal fund shows the ring, amounts and percent', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      FundCard(
        fund: _fund(
          115000,
          deadline: DateTime.now().add(const Duration(days: 200)),
        ),
        currency: 'EUR',
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.text('Summer in Lisbon')).style!.fontSize,
      18,
    );
    expect(find.byType(FundGoalRing), findsOneWidget);
    expect(find.text('✈️'), findsOneWidget);
    expect(find.text('€1.150,00 of €2.400,00'), findsOneWidget);
    expect(find.text('47%'), findsOneWidget);
    expect(find.textContaining('a month to reach it by'), findsOneWidget);
    expect(find.byType(AppBadge), findsNothing);
    expect(find.byType(AppProgressBar), findsNothing);
  });

  testWidgets('a reached goal shows the badge and over-target percent', (
    WidgetTester tester,
  ) async {
    await pumpThemed(
      tester,
      FundCard(fund: _fund(268800), currency: 'EUR'),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    final AppBadge badge = tester.widget(find.byType(AppBadge));
    expect(badge.tone, AppBadgeTone.linked);
    expect(find.text('€2.688,00 of €2.400,00'), findsOneWidget);
  });

  testWidgets('a passed target date says so', (WidgetTester tester) async {
    await pumpThemed(
      tester,
      FundCard(
        fund: _fund(1000, deadline: DateTime(2020, 1, 1)),
        currency: 'EUR',
      ),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    expect(find.text('The target date has passed'), findsOneWidget);
  });

  testBothThemes('a fund without a goal looks as before', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      FundCard(fund: _fund(115000, target: null), currency: 'EUR'),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(find.byType(FundGoalRing), findsNothing);
    expect(find.byType(AppProgressBar), findsNothing);
    expect(tabularRootStyle(tester, '€1.150,00').fontSize, 24);
    expect(tabularRootStyle(tester, '€1.150,00').color, isNot(c.textMuted));
  });
}
