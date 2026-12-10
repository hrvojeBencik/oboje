/// Money formatting and parsing for amounts stored as integer minor units
/// (e.g. cents). Output uses dot thousands separators and comma decimals,
/// matching the design canvas (e.g. "€1.240,50"). Decimals, symbol and its
/// position come from the currency catalogue (`currency_catalogue.dart`).
library;

import 'currency_catalogue.dart';

export 'currency_catalogue.dart' show currencyDigits, currencySymbol;

int _pow10(int exponent) {
  int result = 1;
  for (int i = 0; i < exponent; i++) {
    result *= 10;
  }
  return result;
}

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

final RegExp _hasLetter = RegExp(r'\p{L}', unicode: true);

/// Formats integer minor units as e.g. "€1.240,50" (dot thousands separator,
/// comma decimal separator), driven by the currency catalogue: the number of
/// decimals follows ISO 4217 (none for JPY, three for KWD), and the symbol
/// sits before the amount ("€42,80", "CHF 42,80") or after it with a space
/// ("42,80 kr", "42,80 zł"). A leading symbol containing letters keeps a
/// space. An unknown code renders as "CODE 42,80" with two decimals.
///
/// Negative [minorUnits] always render with a leading U+2212 minus sign
/// ("−€18,00"). When [showSign] is true, non-negative amounts are prefixed
/// with "+".
String formatMoney(
  int minorUnits, {
  required String currency,
  bool showSign = false,
}) {
  final Currency? known = currencyByCode(currency);
  final int digits = known?.digits ?? fallbackCurrencyDigits;
  final int absUnits = minorUnits.abs();
  final int scale = _pow10(digits);
  final String grouped = _groupThousands(absUnits ~/ scale);
  final String number = digits == 0
      ? grouped
      : '$grouped,${(absUnits % scale).toString().padLeft(digits, '0')}';

  final String sign = minorUnits < 0 ? '−' : (showSign ? '+' : '');
  return '$sign${_withSymbol(number, known, currency)}';
}

/// Places the symbol of [known] (or the [code] when the catalogue does not
/// know it) before or after the already formatted [number].
String _withSymbol(String number, Currency? known, String code) {
  if (known == null) return '$code $number';
  if (known.symbolAfter) return '$number ${known.symbol}';
  final String gap = _hasLetter.hasMatch(known.symbol) ? ' ' : '';
  return '${known.symbol}$gap$number';
}

/// The amount being typed on the numpad ([input], e.g. `'1234,5'`) as it is
/// shown: thousands grouped, only the decimals typed so far (so `'64,'`
/// stays `'64,'`), and the symbol in its catalogue position. Returns null
/// for an empty [input].
String? formatAmountInput(String input, {required String currency}) {
  if (input.isEmpty) return null;
  final int comma = input.indexOf(',');
  final String whole = comma == -1 ? input : input.substring(0, comma);
  final String fraction = comma == -1 ? '' : input.substring(comma);
  final String number = '${_groupThousands(int.tryParse(whole) ?? 0)}$fraction';
  return _withSymbol(number, currencyByCode(currency), currency);
}

/// The symbol layout of [currency] around a placeholder amount of zero,
/// e.g. `'€0'` or `'0 kr'`, used as the empty state of the amount field.
String formatAmountPlaceholder({required String currency}) =>
    _withSymbol('0', currencyByCode(currency), currency);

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
    // A leading "0." is never a thousands group ("0.500" is a fraction).
    final bool allGroupsAreThousands =
        !segments[0].startsWith('0') &&
        segments.sublist(1).every(threeDigits.hasMatch);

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
///
/// With [currency] the parser accepts exactly that currency's number of
/// decimals (none for JPY, up to three for KWD) and strips its symbol or
/// code, before or after the number, so `parseMoney(formatMoney(x, ...),
/// currency: c) == x`. Without it, two decimals are assumed and a leading
/// "€", "$" or "RSD" is tolerated.
int? parseMoney(String input, {String? currency}) {
  final int digits = currency == null
      ? fallbackCurrencyDigits
      : currencyDigits(currency);
  final List<String> tokens = currency == null
      ? <String>['€', r'$', 'RSD']
      : <String>[currencySymbol(currency), currency];
  // Longest first so "CA$" wins over "$".
  tokens.sort((String a, String b) => b.length.compareTo(a.length));

  String trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  // Strip an optional sign and an optional currency symbol/code on either
  // side, in whichever order they appear (e.g. "− € 18,00", "18,00 kr").
  bool isNegative = false;
  bool changed = true;
  while (changed && trimmed.isNotEmpty) {
    changed = false;
    if (trimmed.startsWith('-') || trimmed.startsWith('−')) {
      isNegative = true;
      trimmed = trimmed.substring(1).trim();
      changed = true;
    } else if (trimmed.startsWith('+')) {
      trimmed = trimmed.substring(1).trim();
      changed = true;
    }
    for (final String token in tokens) {
      if (trimmed.startsWith(token)) {
        trimmed = trimmed.substring(token.length).trim();
        changed = true;
      } else if (trimmed.endsWith(token)) {
        trimmed = trimmed.substring(0, trimmed.length - token.length).trim();
        changed = true;
      }
    }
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

  if (fractionPart.length > digits) {
    return null;
  }

  final int? majorValue = int.tryParse(integerPart);
  // Too long to be money, and past this the minor units would overflow.
  if (majorValue == null || majorValue > _maxMajorValue) {
    return null;
  }
  final int minorValue = digits == 0
      ? 0
      : int.parse(fractionPart.padRight(digits, '0'));

  final int magnitude = majorValue * _pow10(digits) + minorValue;
  return isNegative ? -magnitude : magnitude;
}

/// Most digits the numpad takes before the decimals (9.999.999.999).
const int maxIntegerDigits = 10;

const int _maxMajorValue = 999999999999;

/// Applies one `AppAmountNumpad` key (a digit, `','` or `'backspace'`) to
/// [input], the raw numpad-built string `parseMoney` later parses.
/// Strips leading zeros (`'0'` then `'5'` -> `'5'`, not `'05'`), allows at
/// most one comma, and ignores digits once [decimals] decimals have been
/// typed (default 2; pass `currencyDigits(code)`) or [maxIntegerDigits]
/// before the comma. With `decimals == 0` the
/// comma key is ignored. Shared by `AddTransactionCubit`
/// (../../features/finance/presentation/bloc/add_transaction_cubit.dart)
/// and `FundFormSheet`
/// (../../features/finance/presentation/widgets/fund_form_sheet.dart).
String applyNumpadKey(String input, String key, {int decimals = 2}) {
  if (key == 'backspace') {
    return input.isEmpty ? input : input.substring(0, input.length - 1);
  }
  if (key == ',') {
    if (decimals == 0) return input;
    return (input.isNotEmpty && !input.contains(',')) ? '$input,' : input;
  }
  final int commaIndex = input.indexOf(',');
  if (commaIndex != -1 && input.length - commaIndex - 1 >= decimals) {
    return input; // Already all decimals typed: ignore further digits.
  }
  if (commaIndex == -1 && input.length >= maxIntegerDigits) {
    return input; // No real amount is longer; more would overflow.
  }
  if (input == '0') {
    return key; // Leading zero stripped: replace, don't append.
  }
  return '$input$key';
}

/// The numpad-built string that would produce [minor] via `parseMoney`
/// (e.g. `1550` -> `'15,50'`), used to seed a numpad-driven amount field
/// from an existing value. [currency] sets the decimals (default 2).
String amountInputFromMinor(int minor, {String? currency}) {
  final int digits = currency == null
      ? fallbackCurrencyDigits
      : currencyDigits(currency);
  final int scale = _pow10(digits);
  final int abs = minor.abs();
  final String sign = minor < 0 ? '-' : '';
  if (digits == 0) return '$sign$abs';
  return '$sign${abs ~/ scale},${(abs % scale).toString().padLeft(digits, '0')}';
}
