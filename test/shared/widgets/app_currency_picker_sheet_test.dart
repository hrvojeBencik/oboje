import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/shared/widgets/app_currency_picker_sheet.dart';

import 'theme_harness.dart';

void main() {
  Future<List<String>> pumpSheet(
    WidgetTester tester, {
    String? regionCode,
    String selected = 'EUR',
  }) async {
    final List<String> picked = <String>[];
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpThemed(
      tester,
      SizedBox(
        height: 700,
        child: CurrencyPickerSheet(
          selected: selected,
          regionCode: regionCode,
          onSelected: picked.add,
        ),
      ),
      brightness: Brightness.light,
    );
    return picked;
  }

  testWidgets('shows Common group first, then all by code', (tester) async {
    await pumpSheet(tester, regionCode: 'RS');
    expect(find.text('Common'), findsOneWidget);
    expect(find.text('All currencies'), findsOneWidget);
    // Region currency leads the common group.
    final double rsd = tester.getTopLeft(find.text('Serbian Dinar').first).dy;
    final double euro = tester.getTopLeft(find.text('Euro').first).dy;
    expect(rsd, lessThan(euro));
  });

  testWidgets('search by name', (tester) async {
    await pumpSheet(tester);
    await tester.enterText(find.byType(TextField), 'polish');
    await tester.pump();
    expect(find.text('Polish Złoty'), findsOneWidget);
    expect(find.text('Euro'), findsNothing);
    expect(find.text('Common'), findsNothing);
  });

  testWidgets('search by code', (tester) async {
    await pumpSheet(tester);
    await tester.enterText(find.byType(TextField), 'jpy');
    await tester.pump();
    expect(find.text('Japanese Yen'), findsOneWidget);
    expect(find.text('Polish Złoty'), findsNothing);
  });

  testWidgets('search by symbol', (tester) async {
    await pumpSheet(tester);
    await tester.enterText(find.byType(TextField), 'zł');
    await tester.pump();
    expect(find.text('Polish Złoty'), findsOneWidget);
  });

  testWidgets('no match shows empty message', (tester) async {
    await pumpSheet(tester);
    await tester.enterText(find.byType(TextField), 'qqqq');
    await tester.pump();
    expect(find.text('No currency found'), findsOneWidget);
  });

  testWidgets('tapping a row reports its code', (tester) async {
    final List<String> picked = await pumpSheet(tester);
    await tester.enterText(find.byType(TextField), 'swiss');
    await tester.pump();
    await tester.tap(find.text('Swiss Franc'));
    await tester.pump();
    expect(picked, <String>['CHF']);
  });

  test('commonCurrencies puts the region first without duplicates', () {
    expect(commonCurrencies('HR').map((c) => c.code), <String>[
      'EUR',
      'USD',
      'GBP',
      'CHF',
    ]);
    expect(commonCurrencies('JP').map((c) => c.code), <String>[
      'JPY',
      'EUR',
      'USD',
      'GBP',
      'CHF',
    ]);
    expect(commonCurrencies(null).length, 4);
  });
}
