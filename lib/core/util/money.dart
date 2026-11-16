/// Money formatting and parsing for amounts stored as integer minor units
/// (e.g. cents). Output uses dot thousands separators and comma decimals,
/// matching the design canvas (e.g. "€1.240,50").
library;

const Map<String, String> _currencySymbols = <String, String>{
  'EUR': '€',
  'USD': r'$',
};

/// Symbol for an ISO currency code, e.g. EUR -> "€". Falls back to the code
/// itself when no symbol is known (e.g. RSD -> "RSD").
String currencySymbol(String currency) =>
    _currencySymbols[currency] ?? currency;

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

/// Formats integer minor units as e.g. "€1.240,50" (symbol directly before
/// the number, dot thousands separator, comma decimal separator). A currency
/// without a symbol falls back to its code and keeps a space ("RSD 5,00").
///
/// Negative [minorUnits] always render with a leading U+2212 minus sign
/// ("−€18,00"). When [showSign] is true, non-negative amounts are prefixed
/// with "+".
String formatMoney(
  int minorUnits, {
  required String currency,
  bool showSign = false,
}) {
  final bool isNegative = minorUnits < 0;
  final int absUnits = minorUnits.abs();
  final int major = absUnits ~/ 100;
  final int minor = absUnits % 100;
  final String grouped = _groupThousands(major);
  final String decimals = minor.toString().padLeft(2, '0');
  final String symbol = currencySymbol(currency);

  final String prefix = isNegative ? '−' : (showSign ? '+' : '');
  final String gap = _currencySymbols.containsKey(currency) ? '' : ' ';

  return '$prefix$symbol$gap$grouped,$decimals';
}

final RegExp _leadingSymbol = RegExp(r'^(€|\$|RSD)\s*');

/// Splits [body] (already stripped of sign and currency symbol) into an
/// integer part and a fraction part according to the separator rules, or
/// returns null when the separators are inconsistent.
({String integerPart, String fractionPart})? _splitSeparators(String body) {
  final bool hasComma = body.contains(',');
  final bool hasDot = body.contains('.');

  if (hasComma && hasDot) {
    // Whichever separator occurs last is the decimal separator; the other
    // is a thousands separator and is stripped.
    final int lastComma = body.lastIndexOf(',');
    final int lastDot = body.lastIndexOf('.');
    final String decimalChar = lastComma > lastDot ? ',' : '.';
    final int decimalIndex = decimalChar == ',' ? lastComma : lastDot;
    final String thousandsChar = decimalChar == ',' ? '.' : ',';
    return (
      integerPart: body
          .substring(0, decimalIndex)
          .replaceAll(thousandsChar, ''),
      fractionPart: body.substring(decimalIndex + 1),
    );
  }

  if (hasComma) {
    final int commaIndex = body.lastIndexOf(',');
    return (
      integerPart: body.substring(0, commaIndex),
      fractionPart: body.substring(commaIndex + 1),
    );
  }

  if (hasDot) {
    final List<String> segments = body.split('.');
    final RegExp threeDigits = RegExp(r'^\d{3}$');
    final bool allGroupsAreThousands = segments
        .sublist(1)
        .every(threeDigits.hasMatch);

    if (segments.length > 2) {
      // Repeated dots: every occurrence must be a thousands separator.
      return allGroupsAreThousands
          ? (integerPart: segments.join(), fractionPart: '')
          : null;
    }

    // Exactly one dot: a thousands separator only when followed by exactly
    // three digits; otherwise it is the decimal separator.
    if (allGroupsAreThousands) {
      return (integerPart: segments.join(), fractionPart: '');
    }
    return (integerPart: segments[0], fractionPart: segments[1]);
  }

  return (integerPart: body, fractionPart: '');
}

/// Parses a human-entered amount such as "1.240,50", "1240.5" or "42" into
/// integer minor units. Returns null when [input] is not a valid amount.
int? parseMoney(String input) {
  String trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  // Strip an optional leading sign and an optional leading currency
  // symbol/code, in whichever order they appear (e.g. "− € 18,00").
  bool isNegative = false;
  for (int i = 0; i < 2; i++) {
    if (trimmed.startsWith('-') || trimmed.startsWith('−')) {
      isNegative = true;
      trimmed = trimmed.substring(1).trim();
      continue;
    }
    final Match? symbolMatch = _leadingSymbol.matchAsPrefix(trimmed);
    if (symbolMatch != null) {
      trimmed = trimmed.substring(symbolMatch.end).trim();
      continue;
    }
    break;
  }

  if (trimmed.isEmpty) {
    return null;
  }

  final ({String integerPart, String fractionPart})? split = _splitSeparators(
    trimmed,
  );
  if (split == null) {
    return null;
  }

  final String integerPart = split.integerPart;
  final String fractionPart = split.fractionPart;

  if (!RegExp(r'^\d+$').hasMatch(integerPart) ||
      (fractionPart.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fractionPart))) {
    return null;
  }

  if (fractionPart.length > 2) {
    return null;
  }

  final int majorValue = int.parse(integerPart);
  final String fraction2 = fractionPart.padRight(2, '0');
  final int minorValue = int.parse(fraction2);

  final int magnitude = majorValue * 100 + minorValue;
  return isNegative ? -magnitude : magnitude;
}

/// Applies one `AppAmountNumpad` key (a digit, `','` or `'backspace'`) to
/// [input], the raw numpad-built string `parseMoney` later parses.
/// Strips leading zeros (`'0'` then `'5'` -> `'5'`, not `'05'`), allows at
/// most one comma, and ignores digits once two decimals have been typed.
/// Shared by `AddTransactionCubit`
/// (../../features/finance/presentation/bloc/add_transaction_cubit.dart)
/// and `FundFormSheet`
/// (../../features/finance/presentation/widgets/fund_form_sheet.dart).
String applyNumpadKey(String input, String key) {
  if (key == 'backspace') {
    return input.isEmpty ? input : input.substring(0, input.length - 1);
  }
  if (key == ',') {
    return (input.isNotEmpty && !input.contains(',')) ? '$input,' : input;
  }
  final int commaIndex = input.indexOf(',');
  if (commaIndex != -1 && input.length - commaIndex - 1 >= 2) {
    return input; // Already two decimals: ignore further digits.
  }
  if (input == '0') {
    return key; // Leading zero stripped: replace, don't append.
  }
  return '$input$key';
}

/// The numpad-built string that would produce [minor] via `parseMoney`
/// (e.g. `1550` -> `'15,50'`), used to seed a numpad-driven amount field
/// from an existing value.
String amountInputFromMinor(int minor) =>
    (minor / 100).toStringAsFixed(2).replaceAll('.', ',');
