import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/finance/domain/balance.dart';
import 'package:twogether_app/features/finance/presentation/widgets/settle_up_sheet.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

import '../../../../shared/widgets/theme_harness.dart';

Widget _body(RunningBalance balance, Future<void> Function() onConfirm) =>
    SingleChildScrollView(
      child: SettleUpSheetBody(
        balance: balance,
        myName: 'Mia',
        partnerName: 'Luka',
        currency: 'EUR',
        onConfirm: onConfirm,
      ),
    );

void main() {
  testBothThemes('shows the direction, the breakdown by month and records', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int recorded = 0;
    await pumpThemed(
      tester,
      _body(
        RunningBalance(
          amount: 8450,
          since: DateTime(2026, 10, 1),
          months: [
            (month: DateTime(2026, 10), amount: 5230),
            (month: DateTime(2026, 11), amount: 3220),
          ],
        ),
        () async => recorded++,
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(
      find.text('This records a payment of € 84,50 from Luka to Mia.'),
      findsOneWidget,
    );
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('€ 52,30'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('€ 32,20'), findsOneWidget);
    expect(find.text('Running balance'), findsOneWidget);
    expect(find.text('Record € 84,50 from Luka'), findsOneWidget);

    await tester.tap(find.text('Record € 84,50 from Luka'));
    expect(recorded, 1);
  });

  testBothThemes('when the user owes, they record a payment to the partner', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      _body(
        RunningBalance(
          amount: -3100,
          months: [(month: DateTime(2026, 11), amount: -3100)],
        ),
        () async {},
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('This records a payment of € 31,00 from Mia to Luka.'),
      findsOneWidget,
    );
    expect(find.text('Record € 31,00 to Luka'), findsOneWidget);
  });

  testBothThemes('All square disables the button', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      _body(RunningBalance.zero, () async {}),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.text('All square'), findsOneWidget);
    final AppButton button = tester.widget(find.byType(AppButton));
    expect(button.onPressed, isNull);
  });
}
