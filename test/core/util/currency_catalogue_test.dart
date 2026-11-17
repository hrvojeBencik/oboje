import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/util/currency_catalogue.dart';
import 'package:twogether_app/core/util/money.dart';

void main() {
  group('catalogue integrity', () {
    test('has well over 150 currencies with unique upper-case codes', () {
      expect(currencyCatalogue.length, greaterThan(150));
      final Set<String> codes = currencyCatalogue
          .map((Currency c) => c.code)
          .toSet();
      expect(codes.length, currencyCatalogue.length);
      for (final Currency c in currencyCatalogue) {
        expect(RegExp(r'^[A-Z]{3}$').hasMatch(c.code), isTrue, reason: c.code);
        expect(<int>[0, 2, 3, 4], contains(c.digits), reason: c.code);
        expect(c.name, isNotEmpty, reason: c.code);
        expect(c.symbol, isNotEmpty, reason: c.code);
      }
    });

    test('is sorted by code', () {
      final List<String> codes = currencyCatalogue
          .map((Currency c) => c.code)
          .toList();
      expect(codes, <String>[...codes]..sort());
    });

    test('spot checks', () {
      expect(currencyByCode('EUR')!.symbol, '€');
      expect(currencyByCode('EUR')!.digits, 2);
      expect(currencyByCode('USD')!.symbol, r'$');
      expect(currencyByCode('JPY')!.digits, 0);
      expect(currencyByCode('KWD')!.digits, 3);
      expect(currencyByCode('RSD')!.symbol, 'din.');
      expect(currencyByCode('RSD')!.symbolAfter, isTrue);
      expect(currencyByCode('HUF')!.digits, 2);
      expect(currencyByCode('SEK')!.symbolAfter, isTrue);
      expect(currencyByCode('NOPE'), isNull);
    });

    test('region currency lookup', () {
      expect(currencyForRegion('HR'), 'EUR');
      expect(currencyForRegion('us'), 'USD');
      expect(currencyForRegion('RS'), 'RSD');
      expect(currencyForRegion('ZZ'), isNull);
      expect(currencyForRegion(null), isNull);
    });
  });

  group('formatMoney by currency', () {
    test('zero-decimal currency', () {
      expect(formatMoney(1500, currency: 'JPY'), '¥1.500');
      expect(formatMoney(-1500, currency: 'KRW'), '−₩1.500');
    });

    test('three-decimal currency', () {
      expect(formatMoney(1234567, currency: 'KWD'), 'KWD 1.234,567');
      expect(formatMoney(5, currency: 'BHD'), 'BHD 0,005');
    });

    test('suffix and prefix symbols', () {
      expect(formatMoney(4280, currency: 'SEK'), '42,80 kr');
      expect(formatMoney(4280, currency: 'PLN'), '42,80 zł');
      expect(formatMoney(4280, currency: 'CZK'), '42,80 Kč');
      expect(formatMoney(4280, currency: 'RSD'), '42,80 din.');
      expect(formatMoney(4280, currency: 'EUR'), '€42,80');
      expect(formatMoney(4280, currency: 'CHF'), 'CHF 42,80');
    });

    test('signs with suffix symbols', () {
      expect(formatMoney(-4280, currency: 'SEK'), '−42,80 kr');
      expect(formatMoney(4280, currency: 'SEK', showSign: true), '+42,80 kr');
    });

    test('unknown code falls back to two decimals', () {
      expect(formatMoney(4280, currency: 'ZZZ'), 'ZZZ 42,80');
      expect(currencyDigits('ZZZ'), 2);
    });
  });

  group('parseMoney by currency', () {
    test('accepts exactly the currency decimals', () {
      expect(parseMoney('1500', currency: 'JPY'), 1500);
      expect(parseMoney('1.500', currency: 'JPY'), 1500);
      expect(parseMoney('15,5', currency: 'JPY'), isNull);
      expect(parseMoney('1,234', currency: 'KWD'), 1234);
      expect(parseMoney('1,2345', currency: 'KWD'), isNull);
      expect(parseMoney('0.500', currency: 'KWD'), 500);
      expect(parseMoney('12,345', currency: 'EUR'), isNull);
    });

    test('strips suffix symbols and signs', () {
      expect(parseMoney('42,80 kr', currency: 'SEK'), 4280);
      expect(parseMoney('−42,80 zł', currency: 'PLN'), -4280);
      expect(parseMoney('+42,80 din.', currency: 'RSD'), 4280);
    });

    test('round trips across the whole catalogue', () {
      const List<int> samples = <int>[0, 5, 99, 100, 123456, 124050, 987654321];
      for (final Currency c in currencyCatalogue) {
        for (final int x in samples) {
          for (final int v in <int>[x, -x]) {
            final String text = formatMoney(v, currency: c.code);
            expect(
              parseMoney(text, currency: c.code),
              v,
              reason: '${c.code} $text',
            );
          }
        }
      }
    });
  });

  group('numpad helpers', () {
    test('zero decimals ignore the comma', () {
      expect(applyNumpadKey('12', ',', decimals: 0), '12');
    });

    test('three decimals accept three digits', () {
      String input = '1';
      for (final String k in <String>[',', '2', '3', '4', '5']) {
        input = applyNumpadKey(input, k, decimals: 3);
      }
      expect(input, '1,234');
    });

    test('amountInputFromMinor follows the currency decimals', () {
      expect(amountInputFromMinor(1550), '15,50');
      expect(amountInputFromMinor(1500, currency: 'JPY'), '1500');
      expect(amountInputFromMinor(1234, currency: 'KWD'), '1,234');
      expect(amountInputFromMinor(5, currency: 'KWD'), '0,005');
    });
  });

  group('formatAmountInput', () {
    test('is null while nothing is typed', () {
      expect(formatAmountInput('', currency: 'EUR'), isNull);
    });

    test('shows only the decimals typed so far, with grouped thousands', () {
      expect(formatAmountInput('64,', currency: 'EUR'), '€64,');
      expect(formatAmountInput('64,3', currency: 'EUR'), '€64,3');
      expect(formatAmountInput('1234567', currency: 'EUR'), '€1.234.567');
    });

    test('puts the symbol where the catalogue says', () {
      expect(formatAmountInput('5', currency: 'SEK'), '5 kr');
      expect(formatAmountInput('500', currency: 'JPY'), '¥500');
      expect(formatAmountInput('1,234', currency: 'KWD'), 'KWD 1,234');
      expect(formatAmountPlaceholder(currency: 'SEK'), '0 kr');
      expect(formatAmountPlaceholder(currency: 'EUR'), '€0');
    });
  });
}
