/// Money formatting and parsing for amounts stored as integer minor units
/// (e.g. cents). Output uses dot thousands separators and comma decimals,
/// matching the design canvas (e.g. "€ 1.240,50").
library;

const Map<String, String> _currencySymbols = <String, String>{
  'EUR': '€',
  'USD': r'$',
};

/// Symbol for an ISO currency code, e.g. EUR -> "€". Falls back to the code
/// itself when no symbol is known (e.g. RSD -> "RSD").
String currencySymbol(String currency) => _currencySymbols[currency] ?? currency;

String _groupThousands(int value) {
  final String digits = value.toString();
  final StringBuffer buffer = StringBuffer();
  final int length = digits.length;
  for (int i = 0; i < length; i++) {
    if (i > 0 && (length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Formats integer minor units as e.g. "€ 1.240,50" (space after the
/// currency symbol, dot thousands separator, comma decimal separator).
///
/// Negative [minorUnits] always render with a leading U+2212 minus sign
/// ("− "). When [showSign] is true, non-negative amounts are prefixed with
/// "+ ".
String formatMoney(int minorUnits, {required String currency, bool showSign = false}) {
  final bool isNegative = minorUnits < 0;
  final int absUnits = minorUnits.abs();
  final int major = absUnits ~/ 100;
  final int minor = absUnits % 100;
  final String grouped = _groupThousands(major);
  final String decimals = minor.toString().padLeft(2, '0');
  final String symbol = currencySymbol(currency);

  final String prefix = isNegative ? '− ' : (showSign ? '+ ' : '');

  return '$prefix$symbol $grouped,$decimals';
}

/// Parses a human-entered amount such as "1.240,50", "1240.5" or "42" into
/// integer minor units. Returns null when [input] is not a valid amount.
int? parseMoney(String input) {
  final String trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final bool hasComma = trimmed.contains(',');
  final bool hasDot = trimmed.contains('.');

  String integerPart;
  String fractionPart;

  if (hasComma && hasDot) {
    // Dot is the thousands separator, comma is the decimal separator.
    final int commaIndex = trimmed.lastIndexOf(',');
    integerPart = trimmed.substring(0, commaIndex).replaceAll('.', '');
    fractionPart = trimmed.substring(commaIndex + 1);
  } else if (hasComma) {
    final int commaIndex = trimmed.lastIndexOf(',');
    integerPart = trimmed.substring(0, commaIndex);
    fractionPart = trimmed.substring(commaIndex + 1);
  } else if (hasDot) {
    final int dotIndex = trimmed.lastIndexOf('.');
    integerPart = trimmed.substring(0, dotIndex);
    fractionPart = trimmed.substring(dotIndex + 1);
  } else {
    integerPart = trimmed;
    fractionPart = '';
  }

  if (fractionPart.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fractionPart)) {
    return null;
  }

  final int? majorValue = int.tryParse(integerPart);
  if (majorValue == null) {
    return null;
  }

  final int sign = majorValue < 0 ? -1 : 1;
  final String fraction2 = fractionPart.padRight(2, '0');
  final int minorValue = fraction2.isEmpty ? 0 : int.parse(fraction2.substring(0, 2));

  return majorValue.abs() * 100 * sign + minorValue * sign;
}
