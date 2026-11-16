import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/presentation/widgets/fund_card.dart';
import 'package:twogether_app/shared/widgets/app_badge.dart';
import 'package:twogether_app/shared/widgets/app_progress_bar.dart';

import '../../../../shared/widgets/theme_harness.dart';

Fund _fund(int balance) => Fund(
  id: 'f1',
  name: 'Summer in Lisbon',
  icon: 'plane',
  targetAmount: 240000,
  deadline: DateTime(2027, 6, 1),
  balance: balance,
);

void main() {
  testBothThemes('heading name, title saved vs muted target, accent track', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<int> balance = ValueNotifier<int>(115000);
    final AppColorTokens c = await pumpThemed(
      tester,
      ValueListenableBuilder<int>(
        valueListenable: balance,
        builder: (_, int b, _) => FundCard(fund: _fund(b), currency: 'EUR'),
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.text('Summer in Lisbon')).style!.fontSize,
      18,
    );
    final Text saved = tester.widget(find.text('€ 1.150,00'));
    expect(saved.style!.fontSize, 24);
    final Text target = tester.widget(find.text('€ 2.400,00'));
    expect(target.style!.color, c.textMuted);
    expect(find.byType(AppBadge), findsNothing);

    final DecoratedBox fill = tester.widget(
      find.descendant(
        of: find.byKey(const Key('appProgressFill')),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((fill.decoration as BoxDecoration).color, c.accent);
    final double before = tester
        .getSize(
          find.descendant(
            of: find.byKey(const Key('appProgressFill')),
            matching: find.byType(DecoratedBox),
          ),
        )
        .width;
    expect(
      before / tester.getSize(find.byType(AppProgressBar)).width,
      closeTo(115000 / 240000, 0.01),
    );

    balance.value = 240000;
    await tester.pump();
    await tester.pump(AppMotion.durationSlow ~/ 2);
    final double mid = tester
        .getSize(
          find.descendant(
            of: find.byKey(const Key('appProgressFill')),
            matching: find.byType(DecoratedBox),
          ),
        )
        .width;
    expect(mid, greaterThan(before));
    await tester.pumpAndSettle();
    final AppBadge badge = tester.widget(find.byType(AppBadge));
    expect(badge.tone, AppBadgeTone.linked);
  });
}
