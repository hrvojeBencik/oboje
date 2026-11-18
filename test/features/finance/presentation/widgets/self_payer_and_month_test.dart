import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/features/finance/presentation/widgets/spending_format.dart';

/// Pumps a [MaterialApp] in [locale] and returns what [read] builds from a
/// context below it.
Future<T> inLocale<T>(
  WidgetTester tester,
  String locale,
  T Function(BuildContext context, AppLocalizations l10n) read,
) async {
  late T out;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (BuildContext context) {
          out = read(context, AppLocalizations.of(context));
          return const SizedBox();
        },
      ),
    ),
  );
  return out;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('payer chip for the signed-in user', () {
    const Map<String, String> chip = <String, String>{
      'en': 'Paid by you',
      'de': 'Von dir bezahlt',
      'fr': 'Payé par toi',
      'es': 'Pagado por ti',
      'it': 'Pagato da te',
      'tr': 'Ödeyen: Sen',
      'pt': 'Pago por você',
      'hr': 'Plaćeno: ti',
    };
    for (final MapEntry<String, String> e in chip.entries) {
      testWidgets('${e.key} reads "${e.value}"', (WidgetTester tester) async {
        final String text = await inLocale(
          tester,
          e.key,
          (_, AppLocalizations l10n) => l10n.chipPaidByYou,
        );
        expect(text, e.value);
      });
    }

    testWidgets('the partner chip still composes the name', (
      WidgetTester tester,
    ) async {
      final String text = await inLocale(
        tester,
        'de',
        (_, AppLocalizations l10n) => l10n.chipPaidBy('Mia'),
      );
      expect(text, 'Bezahlt von Mia');
    });

    testWidgets('caption and settlement forms have a self case', (
      WidgetTester tester,
    ) async {
      final List<String> de = await inLocale(
        tester,
        'de',
        (_, AppLocalizations l) => [
          l.paidByYou,
          l.settlementCaptionYouPaid('Mia'),
          l.settlementCaptionPaidYou('Mia'),
        ],
      );
      expect(de, [
        'von dir bezahlt',
        'Du hast Mia bezahlt',
        'Mia hat dich bezahlt',
      ]);
      final List<String> hr = await inLocale(
        tester,
        'hr',
        (_, AppLocalizations l) => [
          l.paidByYou,
          l.settlementCaptionPaidYou('Mia'),
        ],
      );
      expect(hr, ['plaćeno: ti', 'Plaćeno: Mia → ti']);
      final List<String> fr = await inLocale(
        tester,
        'fr',
        (_, AppLocalizations l) => [
          l.paidByYou,
          l.settlementCaptionYouPaid('Léa'),
        ],
      );
      expect(fr, ['payé par toi', 'Tu as payé Léa']);
    });
  });

  group('month names inside sentences', () {
    final DateTime october = DateTime(2026, 10);
    const Map<String, String> more = <String, String>{
      'fr': '€21,20 de plus qu’en octobre',
      'es': '€21,20 más que en octubre',
      'pt': '€21,20 a mais que em outubro',
      'it': '€21,20 in più rispetto a ottobre',
      'tr': 'ekim ayına göre €21,20 fazla',
      'en': '€21,20 more than October',
      'de': '€21,20 mehr als Oktober',
    };
    for (final MapEntry<String, String> e in more.entries) {
      testWidgets('${e.key} overviewMore', (WidgetTester tester) async {
        final String text = await inLocale(
          tester,
          e.key,
          (BuildContext c, AppLocalizations l) =>
              l.overviewMore('€21,20', spendingMonthInSentence(c, october)),
        );
        expect(text, e.value);
      });
    }

    testWidgets('the standalone heading keeps its capital', (
      WidgetTester tester,
    ) async {
      final String title = await inLocale(
        tester,
        'fr',
        (BuildContext c, _) => spendingMonthName(c, october),
      );
      expect(title, 'Octobre');
    });
  });
}
