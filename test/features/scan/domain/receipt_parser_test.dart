import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/scan/domain/receipt_parser.dart';
import 'package:oboje_app/features/scan/domain/receipt_scan.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';

List<RecognizedLine> plain(List<String> lines) => <RecognizedLine>[
  for (final String l in lines) RecognizedLine(l),
];

final DateTime today = DateTime(2026, 12, 9);

ReceiptScan parse(List<String> lines) =>
    ReceiptParser.parse(plain(lines), today: today);

void main() {
  group('total by keyword', () {
    test('Croatian fiscal receipt: ZA PLATITI beats UKUPNO and PDV', () {
      final ReceiptScan r = parse(<String>[
        'KONZUM d.o.o.',
        'Račun br. 1234-5',
        'Mlijeko 1L   1,29',
        'Kruh bijeli   2,10',
        'Sir   5,40',
        'UKUPNO   8,79',
        'PDV 5%   0,42',
        'ZA PLATITI   8,79 EUR',
        'KARTICA   8,79',
        '12.03.2026 18:42',
      ]);
      expect(r.totalCents, 879);
      expect(r.date, DateTime(2026, 3, 12));
      expect(r.confidence, greaterThan(0.9));
    });

    test('Croatian receipt with kuna conversion keeps the euro total', () {
      final ReceiptScan r = parse(<String>[
        'Artikl 1   10,00',
        'UKUPNO EUR   12,50',
        'UKUPNO HRK   94,18',
        'Tečaj 7,53450',
      ]);
      expect(r.totalCents, 1250);
    });

    test('Serbian receipt: UKUPAN IZNOS with thousands separator', () {
      final ReceiptScan r = parse(<String>[
        'MAXI',
        'Hleb 89,99',
        'Mleko 129,99',
        'Ukupan iznos: 1.219,98 RSD',
        'Gotovina 1.500,00',
        'Povraćaj 280,02',
        '05.12.2026. 10:31',
      ]);
      expect(r.totalCents, 121998);
      expect(r.date, DateTime(2026, 12, 5));
    });

    test('Serbian: ZA UPLATU', () {
      final ReceiptScan r = parse(<String>[
        'Ukupno 500,00',
        'Za uplatu 450,00',
        'Gotovina 500,00',
        'Kusur 50,00',
      ]);
      expect(r.totalCents, 45000);
    });

    test('German: SUMME with change lines', () {
      final ReceiptScan r = parse(<String>[
        'REWE Markt GmbH',
        'Butter 1,89',
        'Brot 2,49',
        'SUMME EUR 4,38',
        'Gegeben bar 10,00',
        'Rückgeld 5,62',
        'enthaltene MwSt 7% 0,29',
        '03.12.2026 16:05',
      ]);
      expect(r.totalCents, 438);
      expect(r.date, DateTime(2026, 12, 3));
    });

    test('German: ZU ZAHLEN', () {
      expect(
        parse(<String>['Zwischensumme 20,00', 'Zu zahlen 18,50']).totalCents,
        1850,
      );
    });

    test('German: GESAMT with MwSt included', () {
      expect(
        parse(<String>['Gesamt inkl. MwSt 99,90', 'MwSt 19% 15,95']).totalCents,
        9990,
      );
    });

    test('Italian: TOTALE COMPLESSIVO', () {
      final ReceiptScan r = parse(<String>[
        'COOP',
        'Pasta 1,20',
        'Subtotale 11,20',
        'TOTALE EURO 11,20',
        'Resto 0,00',
        'IVA 10% 1,02',
        '28/11/2026 12:10',
      ]);
      expect(r.totalCents, 1120);
      expect(r.date, DateTime(2026, 11, 28));
    });

    test('Italian: DA PAGARE', () {
      expect(
        parse(<String>['Totale 12,00', 'Sconto 2,00', 'Da pagare 10,00'])
            .totalCents,
        1000,
      );
    });

    test('Spanish: TOTAL A PAGAR and IMPORTE', () {
      expect(
        parse(<String>[
          'IVA 21% 3,50',
          'Importe 20,16',
          'TOTAL A PAGAR: 20,16 €',
        ]).totalCents,
        2016,
      );
      expect(parse(<String>['Importe 20,16', 'Cambio 0,00']).totalCents, 2016);
    });

    test('French: MONTANT and NET A PAYER', () {
      expect(
        parse(<String>[
          'TVA 5,5% 0,50',
          'Sous-total 9,00',
          'NET À PAYER 9,00 EUR',
        ]).totalCents,
        900,
      );
      expect(parse(<String>['Montant 14,30', 'Rendu 0,70']).totalCents, 1430);
    });

    test('Turkish: TOPLAM and KDV, KUSUR', () {
      final ReceiptScan r = parse(<String>[
        'MIGROS',
        'KDV %8 12,40',
        'TOPLAM *129,50',
        'NAKİT 150,00',
        'PARA ÜSTÜ 20,50',
        '14-11-2026 19:20',
      ]);
      expect(r.totalCents, 12950);
      expect(r.date, DateTime(2026, 11, 14));
    });

    test('English: TOTAL after SUBTOTAL and TAX, with currency before', () {
      final ReceiptScan r = parse(<String>[
        'Coffee 3.50',
        'Bagel 4.25',
        'SUBTOTAL 7.75',
        'TAX 0.62',
        'TOTAL \$8.37',
        'CASH 10.00',
        'CHANGE 1.63',
      ]);
      expect(r.totalCents, 837);
    });

    test('English: thousands with comma and decimal point', () {
      expect(parse(<String>['Total 1,234.56']).totalCents, 123456);
    });

    test('space thousands separator', () {
      expect(parse(<String>['UKUPNO 1 234,50 KM']).totalCents, 123450);
    });

    test('Bosnian: KM currency', () {
      expect(
        parse(<String>['UKUPNO: 23,40 KM', 'PDV 17% 3,40']).totalCents,
        2340,
      );
    });

    test('Swiss: CHF', () {
      expect(parse(<String>['Total CHF 45.80']).totalCents, 4580);
    });

    test('amount on the line below the keyword', () {
      expect(parse(<String>['UKUPNO', '15,90 EUR', 'Hvala']).totalCents, 1590);
    });

    test('OCR noise in keyword case and accents', () {
      expect(
        parse(<String>['Ukupno:  7,00', 'za  platiťi 7,00']).totalCents,
        700,
      );
    });

    test('a bare integer after the keyword counts', () {
      expect(parse(<String>['UKUPNO 120 RSD']).totalCents, 12000);
    });

    test('quantity before the amount is skipped', () {
      expect(parse(<String>['UKUPNO 3 kom 12,00']).totalCents, 1200);
    });

    test('keeps the biggest of repeated UKUPNO rows', () {
      expect(
        parse(<String>['UKUPNO 5,00', 'UKUPNO 12,00', 'UKUPNO 7,00'])
            .totalCents,
        1200,
      );
    });

    test('discount rows are not totals', () {
      expect(
        parse(<String>['Ukupno popust 1,00', 'Ukupno 9,00']).totalCents,
        900,
      );
    });

    test('card number digits never become a total', () {
      expect(
        parse(<String>['Kartica 4111111111111111', 'UKUPNO 9,99']).totalCents,
        999,
      );
    });
  });

  group('total by fallback', () {
    test('largest decimal amount in the lower half', () {
      final ReceiptScan r = parse(<String>[
        'Dućan Marko',
        'Kruh 1,50',
        'Sok 2,20',
        'Jaja 3,10',
        'Čokolada 1,80',
        'Sir 6,00',
        '14,60',
        'Hvala na posjetu',
      ]);
      expect(r.totalCents, 1460);
      expect(r.confidence, lessThan(0.6));
    });

    test('cash and change rows are ignored', () {
      final ReceiptScan r = parse(<String>[
        'Kafić',
        'Kava 1,50',
        'Sok 2,00',
        'Račun 3,50',
        'Gotovina 20,00',
        'Povrat 16,50',
      ]);
      expect(r.totalCents, 350);
    });

    test('nothing found gives no total', () {
      final ReceiptScan r = parse(<String>['Hvala na posjetu', 'Dođite opet']);
      expect(r.totalCents, isNull);
      expect(r.foundAnything, isFalse);
      expect(r.confidence, 0);
    });

    test('empty input', () {
      expect(
        ReceiptParser.parse(
          const <RecognizedLine>[],
          today: today,
        ).foundAnything,
        isFalse,
      );
    });
  });

  group('geometry', () {
    RecognizedLine box(
      String text,
      double left,
      double top, {
      double w = 0.3,
    }) => RecognizedLine(text, left: left, top: top, width: w, height: 0.02);

    test('keyword and amount on the same visual row are joined', () {
      final ReceiptScan r = ReceiptParser.parse(<RecognizedLine>[
        box('Mlijeko', 0.1, 0.10),
        box('1,29', 0.7, 0.101, w: 0.1),
        box('UKUPNO', 0.1, 0.60),
        box('PDV 5%', 0.1, 0.64),
        box('0,42', 0.7, 0.641, w: 0.1),
        box('8,79', 0.7, 0.601, w: 0.1),
        box('ZA PLATITI', 0.1, 0.70),
        box('8,79', 0.7, 0.699, w: 0.1),
      ], today: today);
      expect(r.totalCents, 879);
    });

    test('reading order of a column of keywords then a column of amounts', () {
      final ReceiptScan r = ReceiptParser.parse(<RecognizedLine>[
        box('Sir', 0.05, 0.20),
        box('Kruh', 0.05, 0.25),
        box('UKUPNO', 0.05, 0.50),
        box('5,00', 0.8, 0.20, w: 0.1),
        box('2,00', 0.8, 0.25, w: 0.1),
        box('7,00', 0.8, 0.50, w: 0.1),
      ], today: today);
      expect(r.totalCents, 700);
    });

    test('fallback uses the lower half of the text, not of the page', () {
      final ReceiptScan r = ReceiptParser.parse(<RecognizedLine>[
        box('Naslov', 0.1, 0.40),
        box('99,00', 0.7, 0.42, w: 0.1),
        box('Ostalo', 0.1, 0.60),
        box('5,00', 0.7, 0.80, w: 0.1),
        box('12,00', 0.7, 0.85, w: 0.1),
      ], today: today);
      expect(r.totalCents, 1200);
    });
  });

  group('date', () {
    ReceiptScan withDate(String d) =>
        ReceiptParser.parse(plain(<String>['UKUPNO 1,00', d]), today: today);

    test('dd.mm.yyyy with trailing dot and time', () {
      expect(withDate('09.12.2026. 14:00').date, DateTime(2026, 12, 9));
    });
    test(
      'dd.mm.yy',
      () => expect(withDate('15.06.26').date, DateTime(2026, 6, 15)),
    );
    test(
      'dd/mm/yyyy',
      () => expect(withDate('01/02/2026').date, DateTime(2026, 2, 1)),
    );
    test(
      'dd-mm-yyyy',
      () => expect(withDate('31-01-2026 08:15').date, DateTime(2026, 1, 31)),
    );
    test(
      'yyyy-mm-dd',
      () => expect(withDate('2026-03-04 09:30:11').date, DateTime(2026, 3, 4)),
    );
    test('spaces after the dots', () {
      expect(withDate('12. 03. 2026.').date, DateTime(2026, 3, 12));
    });
    test('month first when the second number is above 12', () {
      expect(withDate('11/25/2026').date, DateTime(2026, 11, 25));
    });
    test('impossible dates are rejected', () {
      expect(withDate('31.02.2026').date, isNull);
      expect(withDate('45.01.2026').date, isNull);
      expect(withDate('13.13.2026').date, isNull);
    });
    test('future dates are rejected', () {
      expect(withDate('10.12.2026').date, isNull);
      expect(withDate('01.01.2027').date, isNull);
    });
    test(
      'today is fine',
      () => expect(withDate('09.12.2026').date, DateTime(2026, 12, 9)),
    );
    test('prefers the row with a time or a date word', () {
      final ReceiptScan r = ReceiptParser.parse(
        plain(<String>[
          'Vrijedi do 01.01.2026',
          'UKUPNO 1,00',
          'Datum: 05.05.2026',
        ]),
        today: today,
      );
      expect(r.date, DateTime(2026, 5, 5));
    });
    test('no date keeps null', () {
      expect(
        ReceiptParser.parse(plain(<String>['UKUPNO 1,00']), today: today).date,
        isNull,
      );
    });
    test('date alone still gives a result', () {
      final ReceiptScan r = ReceiptParser.parse(
        plain(<String>['05.05.2026']),
        today: today,
      );
      expect(r.totalCents, isNull);
      expect(r.date, DateTime(2026, 5, 5));
      expect(r.foundAnything, isTrue);
    });
  });

  group('5.3 edge cases and currency precision', () {
    test('2-digit-year date is never parsed as a decimal total', () {
      final ReceiptScan r = parse(<String>[
        'Kafić',
        'KAVA 2,50',
        'KROASAN 1,80',
        '12.05.26 14:32',
      ]);
      // Lower half has KROASAN 1,80 and date 12.05.26; the date must not win
      // as 1.205,26.
      expect(r.totalCents, 180);
      expect(r.date, DateTime(2026, 5, 12));
    });

    test('malformed dot groupings like 99.05.26 or 1.2.34 are rejected', () {
      final ReceiptScan r = parse(<String>[
        'Header',
        'Line 1',
        'Item 4,20',
        'Ref 99.05.26',
        'Code 1.2.34',
      ]);
      expect(r.totalCents, 420);
    });

    test('ignores cash tendered and discounts in ES, IT, PT, DE, FR, HR', () {
      expect(
        parse(<String>['TOTAL 18,50', 'TOTAL EFECTIVO 50,00']).totalCents,
        1850,
      );
      expect(
        parse(<String>['TOTALE 18,50', 'TOTALE CONTANTI 50,00']).totalCents,
        1850,
      );
      expect(
        parse(<String>['TOTAL 18,50', 'DINHEIRO 50,00', 'TROCO 31,50'])
            .totalCents,
        1850,
      );
      expect(
        parse(<String>['TOTAL 18,50', 'TOTAL DESCONTO 20,00']).totalCents,
        1850,
      );
      expect(
        parse(<String>['SUMME 18,50', 'SUMME BARGELD 50,00']).totalCents,
        1850,
      );
      expect(
        parse(<String>['TOTAL 18,50', 'TOTAL MONNAIE 31,50']).totalCents,
        1850,
      );
      expect(
        parse(<String>['UKUPNO 18,50', 'UKUPNO RABAT 25,00']).totalCents,
        1850,
      );
    });

    test('multi-column total row picks the rightmost (gross) amount', () {
      final ReceiptScan r = parse(<String>['UKUPNO S PDV: 10,00  2,50  12,50']);
      expect(r.totalCents, 1250);
    });

    test('negative-prefixed amounts are rejected', () {
      expect(
        parse(<String>['TOTAL 12,50', 'TOTAL -50,00', 'TOTAL −60,00'])
            .totalCents,
        1250,
      );
      expect(
        parse(<String>['Item 3,00', 'Item 4,00', 'Refund -99,00']).totalCents,
        400,
      );
    });

    test(
      '3-decimal currency (KWD) parses 3-decimal totals without 1000x blowup',
      () {
        final ReceiptScan r = ReceiptParser.parse(
          plain(<String>['ITEM 12.500', 'TOTAL 12.500 KWD']),
          today: today,
          currencyDigits: 3,
        );
        expect(r.totalMinor(3), 12500);

        final ReceiptScan subUnit = ReceiptParser.parse(
          plain(<String>['TOTAL 0.750 KWD']),
          today: today,
          currencyDigits: 3,
        );
        expect(subUnit.totalMinor(3), 750);

        final ReceiptScan thousands = ReceiptParser.parse(
          plain(<String>['TOTAL 1,234.500 KWD']),
          today: today,
          currencyDigits: 3,
        );
        expect(thousands.totalMinor(3), 1234500);
      },
    );

    test('0-decimal currency (JPY/VND/KRW) supports integer fallback and >1M totals', () {
      final ReceiptScan jpyFallback = ReceiptParser.parse(
        plain(<String>[
          'カフェ',
          'コーヒー 500',
          'ケーキ 1,000',
          '合計 ¥1,500',
          '2026/05/12 14:32',
        ]),
        today: today,
        currencyDigits: 0,
      );
      expect(jpyFallback.totalMinor(0), 1500);
      expect(jpyFallback.date, DateTime(2026, 5, 12));

      final ReceiptScan vndLarge = ReceiptParser.parse(
        plain(<String>['TOTAL 1.500.000 VND']),
        today: today,
        currencyDigits: 0,
      );
      expect(vndLarge.totalMinor(0), 1500000);

      final ReceiptScan vndSpace = ReceiptParser.parse(
        plain(<String>['TOTAL 2 500 000 VND']),
        today: today,
        currencyDigits: 0,
      );
      expect(vndSpace.totalMinor(0), 2500000);
    });
  });
}
