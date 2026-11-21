import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/month_summary.dart';
import 'package:oboje_app/features/home/presentation/widgets/home_spend_hero.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';

Future<void> _pump(
  WidgetTester tester,
  MonthSummary summary, {
  Locale locale = const Locale('en'),
  VoidCallback? onTap,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: HomeSpendHero(summary: summary, currency: 'EUR', onTap: onTap),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _amount(String text) => find.byWidgetPredicate(
  (Widget w) => w is AppAmountText && w.text == text,
);

void main() {
  testWidgets('names the month, the total and the expense count', (
    tester,
  ) async {
    await _pump(
      tester,
      MonthSummary(
        month: DateTime(2026, 11),
        spend: 124050,
        income: 0,
        expenseCount: 2,
      ),
    );

    expect(find.byKey(const Key('homeSpendHero')), findsOneWidget);
    expect(find.text('Spent together in November'), findsOneWidget);
    expect(_amount('€1.240,50'), findsOneWidget);
    expect(find.text('2 expenses'), findsOneWidget);
    expect(find.textContaining('owe'), findsNothing);
  });

  testWidgets('a month with nothing spent reads zero, not blank', (
    tester,
  ) async {
    await _pump(
      tester,
      MonthSummary(
        month: DateTime(2026, 11),
        spend: 0,
        income: 50000,
        expenseCount: 0,
      ),
    );

    expect(_amount('€0,00'), findsOneWidget);
    expect(find.text('0 expenses'), findsOneWidget);
  });

  testWidgets('Croatian names the month without needing a case ending', (
    tester,
  ) async {
    await _pump(
      tester,
      MonthSummary(
        month: DateTime(2026, 11),
        spend: 500,
        income: 0,
        expenseCount: 3,
      ),
      locale: const Locale('hr'),
    );

    expect(find.text('Zajednički troškovi · studeni'), findsOneWidget);
    expect(find.text('3 troška'), findsOneWidget);
  });

  testWidgets('tapping it calls onTap', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      MonthSummary(
        month: DateTime(2026, 11),
        spend: 500,
        income: 0,
        expenseCount: 1,
      ),
      onTap: () => taps++,
    );

    await tester.tap(find.byKey(const Key('homeSpendHero')));
    expect(taps, 1);
  });
}
