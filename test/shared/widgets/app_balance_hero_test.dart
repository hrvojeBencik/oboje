import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';
import 'package:twogether_app/shared/widgets/app_balance_hero.dart';

import 'theme_harness.dart';

Finder _amount(String text) =>
    find.byWidgetPredicate((Widget w) => w is AppAmountText && w.text == text);

Color _heroFill(WidgetTester tester) {
  final Container box = tester.widget(
    find
        .descendant(
          of: find.byType(AppBalanceHero),
          matching: find.byType(Container),
        )
        .first,
  );
  return (box.decoration! as BoxDecoration).color!;
}

void main() {
  testBothThemes('partner owes: sentence, amount, caption and Settle up', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int settled = 0;
    final AppColorTokens c = await pumpThemed(
      tester,
      AppBalanceHero(
        balance: 8450,
        partnerName: 'Luka',
        currency: 'EUR',
        since: DateTime(2026, 10, 1),
        onSettle: () => settled++,
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(find.text('Luka owes you'), findsOneWidget);
    expect(_amount('€ 84,50'), findsOneWidget);
    expect(find.text('Running balance since Oct 1'), findsOneWidget);
    expect(_heroFill(tester), c.hero);
    final Text sentence = tester.widget(find.text('Luka owes you'));
    expect(sentence.style!.color, c.onHero.withValues(alpha: 0.74));

    await tester.tap(find.text('Settle up'));
    expect(settled, 1);
  });

  testBothThemes('the user owes: amount is unsigned', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      AppBalanceHero(
        balance: -3100,
        partnerName: 'Luka',
        currency: 'EUR',
        since: DateTime(2026, 10, 1),
        onSettle: () {},
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.text('You owe Luka'), findsOneWidget);
    expect(_amount('€ 31,00'), findsOneWidget);
    expect(find.text('Settle up'), findsOneWidget);
  });

  testBothThemes('all square: no Settle up, merged disc shown', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      AppBalanceHero(
        balance: 0,
        partnerName: 'Luka',
        currency: 'EUR',
        since: DateTime(2026, 11, 12),
        onSettle: () {},
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.text('All square'), findsOneWidget);
    expect(_amount('€ 0,00'), findsOneWidget);
    expect(find.text('Settle up'), findsNothing);
    expect(find.byKey(const Key('balanceSquareDisc')), findsOneWidget);
    expect(find.text('Running balance since Nov 12'), findsOneWidget);
  });

  testBothThemes('the amount rolls from zero when it first shows', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      const AppBalanceHero(balance: 5000, partnerName: 'Luka', currency: 'EUR'),
      brightness: brightness,
    );
    expect(_amount('€ 0,00'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(_amount('€ 50,00'), findsOneWidget);
    // No date yet: no caption.
    expect(find.textContaining('Running balance since'), findsNothing);
  });
}
