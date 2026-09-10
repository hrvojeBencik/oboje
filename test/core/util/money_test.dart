import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/util/money.dart';

void main() {
  group('formatMoney', () {
    test('formats positive amount with thousands grouping', () {
      expect(formatMoney(124050, currency: 'EUR'), '€ 1.240,50');
    });

    test('formats zero', () {
      expect(formatMoney(0, currency: 'EUR'), '€ 0,00');
    });

    test('formats negative amount with minus sign', () {
      expect(formatMoney(-1800, currency: 'EUR'), '− € 18,00');
    });

    test('formats positive amount with explicit sign', () {
      expect(
        formatMoney(190000, currency: 'EUR', showSign: true),
        '+ € 1.900,00',
      );
    });

    test('formats unknown currency code using the code itself', () {
      expect(formatMoney(500, currency: 'RSD'), 'RSD 5,00');
    });
  });

  group('parseMoney', () {
    test('parses dot-thousands comma-decimal format', () {
      expect(parseMoney('1.240,50'), 124050);
    });

    test('parses dot-decimal format', () {
      expect(parseMoney('1240.5'), 124050);
    });

    test('parses whole number with no separators', () {
      expect(parseMoney('42'), 4200);
    });

    test('returns null for invalid input', () {
      expect(parseMoney('abc'), isNull);
    });

    test('returns null for empty input', () {
      expect(parseMoney(''), isNull);
    });
  });

  group('currencySymbol', () {
    test('EUR maps to euro sign', () {
      expect(currencySymbol('EUR'), '€');
    });

    test('USD maps to dollar sign', () {
      expect(currencySymbol('USD'), r'$');
    });

    test('unknown code returns the code itself', () {
      expect(currencySymbol('RSD'), 'RSD');
    });
  });
}
