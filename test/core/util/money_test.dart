import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/util/money.dart';

void main() {
  group('formatMoney', () {
    test('formats positive amount with thousands grouping', () {
      expect(formatMoney(124050, currency: 'EUR'), '€1.240,50');
    });

    test('formats zero', () {
      expect(formatMoney(0, currency: 'EUR'), '€0,00');
    });

    test('formats negative amount with minus sign', () {
      expect(formatMoney(-1800, currency: 'EUR'), '−€18,00');
    });

    test('formats positive amount with explicit sign', () {
      expect(
        formatMoney(190000, currency: 'EUR', showSign: true),
        '+€1.900,00',
      );
    });

    test('formats unknown currency code using the code itself', () {
      expect(formatMoney(500, currency: 'XXX'), 'XXX 5,00');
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

  group('parseMoney separators', () {
    test('single dot followed by three digits is thousands separator', () {
      expect(parseMoney('1.240'), 124000);
    });

    test('repeated dots are all thousands separators', () {
      expect(parseMoney('1.000.000'), 100000000);
    });

    test('single dot followed by one digit is decimal separator', () {
      expect(parseMoney('1.5'), 150);
    });

    test('single dot followed by one digit after other digits', () {
      expect(parseMoney('1240.5'), 124050);
    });

    test('dot thousands, comma decimal', () {
      expect(parseMoney('1.240,50'), 124050);
    });

    test('comma thousands, dot decimal', () {
      expect(parseMoney('1,240.50'), 124050);
    });

    test('comma-only decimal with leading zero', () {
      expect(parseMoney('0,5'), 50);
    });

    test('comma-only decimal single digit', () {
      expect(parseMoney('1,5'), 150);
    });

    test('more than two decimal digits after comma returns null', () {
      expect(parseMoney('12,345'), isNull);
    });

    test('more than two decimal digits after dot returns null', () {
      expect(parseMoney('1.2345'), isNull);
    });

    test('repeated dots not followed by three digits returns null', () {
      expect(parseMoney('1.24.5'), isNull);
    });

    test('leading ASCII hyphen sign', () {
      expect(parseMoney('-5'), -500);
    });

    test('leading unicode minus sign with currency symbol', () {
      expect(parseMoney('−€18,00'), -1800);
    });

    test('leading currency symbol with dot thousands and comma decimal', () {
      expect(parseMoney('€1.240,50'), 124050);
    });

    test('leading currency code', () {
      expect(parseMoney('RSD 5,00'), 500);
      expect(parseMoney('XXX 5,00', currency: 'XXX'), 500);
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
      expect(currencySymbol('XXX'), 'XXX');
    });
  });

  test('parseMoney refuses numbers too long to be money', () {
    expect(parseMoney('9' * 17, currency: 'EUR'), isNull);
    expect(parseMoney('9' * 25, currency: 'EUR'), isNull);
  });
}
