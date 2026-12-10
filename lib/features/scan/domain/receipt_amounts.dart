/// A number found in a line of receipt text, in the minor units of the
/// currency it was parsed for (hundredths by default).
class ReceiptAmount {
  const ReceiptAmount(this.minor, {required this.hasDecimals, this.end = 0});

  /// Amount in minor units of the parsed currency (`10^currencyDigits` per
  /// major unit).
  final int minor;

  /// Backwards-compatible alias for [minor] when parsed with 2 decimals.
  int get cents => minor;

  /// Whether the number was written with decimals ("12,50") rather than a
  /// bare integer ("12").
  final bool hasDecimals;

  /// Offset of the end of the number in the line it came from.
  final int end;
}

final RegExp _numberToken = RegExp(r'\d[\d.,]*\d|\d');
final RegExp _dateToken = RegExp(
  r'(?<!\d)(?:\d{4}\s?[./-]\s?\d{1,2}\s?[./-]\s?\d{1,2}|\d{1,2}\s?[./-]\s?\d{1,2}\s?[./-]\s?(?:\d{4}|\d{2}))\.?(?!\d)',
);
final RegExp _timeToken = RegExp(r'(?<!\d)\d{1,2}:\d{2}(?::\d{2})?(?!\d)');
final RegExp _firstSpaceGroup = RegExp(r'^[1-9]\d{0,2}$');
final RegExp _trailingSpaceGroup2 = RegExp(r'^\d{3}(?:[.,]\d{1,2})?$');
final RegExp _trailingSpaceGroup3 = RegExp(r'^\d{3}(?:[.,]\d{1,3})?$');
final RegExp _groupedDot = RegExp(r'^\d{1,3}(?:\.\d{3})+$');
final RegExp _groupedComma = RegExp(r'^\d{1,3}(?:,\d{3})+$');

/// Largest amount a 2-decimal receipt total can plausibly be (1,000,000.00).
const int kMaxReceiptCents = 100000000;

/// Largest plausible receipt total in minor units for [currencyDigits].
/// Zero-decimal currencies (VND/IDR/KRW/JPY) routinely exceed 1,000,000;
/// 3-decimal currencies (KWD/BHD/OMR) need 10× the minor units of 2-decimal.
int maxReceiptMinor(int currencyDigits) => switch (currencyDigits) {
  0 => 1000000000,
  3 => 1000000000,
  _ => kMaxReceiptCents,
};

String _maskDatesAndTimes(String text) {
  String out = text.replaceAllMapped(
    _dateToken,
    (Match m) => ' ' * (m.end - m.start),
  );
  out = out.replaceAllMapped(
    _timeToken,
    (Match m) => ' ' * (m.end - m.start),
  );
  return out;
}

/// Every amount in [text], in order. Understands "1.234,56", "1,234.56",
/// "1 234,56", "12,50", "12.50" and 3-decimal ("12.500") / 0-decimal
/// ("1.500.000") amounts; skips dates, times, negative-prefixed amounts,
/// percentages ("25%") and numbers that are clearly not money (long digit
/// runs such as card numbers).
List<ReceiptAmount> findAmounts(String text, {int currencyDigits = 2}) {
  final String masked = _maskDatesAndTimes(text);
  final List<RegExpMatch> matches = _numberToken.allMatches(masked).toList();
  final List<ReceiptAmount> out = <ReceiptAmount>[];
  final RegExp trailingGroup = currencyDigits == 3
      ? _trailingSpaceGroup3
      : _trailingSpaceGroup2;
  for (int i = 0; i < matches.length; i++) {
    final int start = matches[i].start;
    int end = matches[i].end;
    String token = matches[i].group(0)!;
    // "1 234,56" or "1 500 000": a 1–3 digit leading group (no leading 0),
    // followed by one or more space-separated 3-digit groups (the last may
    // carry decimals).
    bool canJoinSpaceGroup = _firstSpaceGroup.hasMatch(token);
    while (canJoinSpaceGroup && i + 1 < matches.length) {
      final RegExpMatch next = matches[i + 1];
      final String nextToken = next.group(0)!;
      if (next.start == end + 1 &&
          masked[end] == ' ' &&
          trailingGroup.hasMatch(nextToken)) {
        token = '$token$nextToken';
        end = next.end;
        i++;
        canJoinSpaceGroup = !nextToken.contains('.') && !nextToken.contains(',');
      } else {
        break;
      }
    }
    // Reject negative-prefixed amounts ("-2,00", "−2,00", "-$2.00", "€-2,00").
    int prefix = start - 1;
    if (prefix >= 0 && '€\$£₺'.contains(masked[prefix])) {
      prefix--;
    }
    if (prefix >= 0 && (masked[prefix] == '-' || masked[prefix] == '−')) {
      continue;
    }
    final String after = end < masked.length
        ? masked.substring(end).trimLeft()
        : '';
    if (after.startsWith('%')) continue;
    final ReceiptAmount? amount = _parse(
      token,
      end,
      currencyDigits: currencyDigits,
    );
    if (amount != null) out.add(amount);
  }
  return out;
}

ReceiptAmount? _parse(String token, int end, {int currencyDigits = 2}) {
  final int scale = switch (currencyDigits) {
    0 => 1,
    3 => 1000,
    _ => 100,
  };
  final int maxIntDigits = currencyDigits == 0 ? 9 : 7;
  final int lastSep = _lastSeparator(token);
  if (lastSep == -1) {
    if (token.length > maxIntDigits) return null;
    // Multi-digit numbers with a leading zero ("001234", "03") are codes, not
    // monetary totals.
    if (token.length > 1 && token.startsWith('0')) return null;
    final int? whole = int.tryParse(token);
    if (whole == null) return null;
    return ReceiptAmount(whole * scale, hasDecimals: false, end: end);
  }
  final String lastSepChar = token[lastSep];
  final String tail = token.substring(lastSep + 1);
  final String head = token.substring(0, lastSep);
  final bool headHasDot = head.contains('.');
  final bool headHasComma = head.contains(',');
  if (headHasDot && headHasComma) return null;
  final String? headSep = headHasDot
      ? '.'
      : headHasComma
      ? ','
      : null;
  if (headSep != null) {
    final bool validGrouping = headSep == '.'
        ? _groupedDot.hasMatch(head)
        : _groupedComma.hasMatch(head);
    if (!validGrouping) return null;
  }
  final String headDigits = head.replaceAll(RegExp(r'[.,]'), '');
  if (headDigits.isEmpty || headDigits.length > maxIntDigits) return null;

  if (tail.length == 1 || tail.length == 2) {
    // A decimal separator cannot be the same character as a thousands separator
    // in `head` (e.g. "12.05.26").
    if (headSep != null && headSep == lastSepChar) return null;
    final int? whole = int.tryParse(headDigits);
    final int? fracCents = int.tryParse(tail.padRight(2, '0'));
    if (whole == null || fracCents == null) return null;
    final int minor = switch (currencyDigits) {
      0 => ((whole * 100 + fracCents) / 100).round(),
      3 => (whole * 100 + fracCents) * 10,
      _ => whole * 100 + fracCents,
    };
    return ReceiptAmount(minor, hasDecimals: true, end: end);
  }
  if (tail.length == 3) {
    if (currencyDigits == 3 && headSep != lastSepChar) {
      // In 3-decimal currencies (KWD, BHD, OMR, ...), "12.500" or "1,234.500"
      // or "0.750" is a 3-decimal amount.
      final int? whole = int.tryParse(headDigits);
      final int? frac = int.tryParse(tail);
      if (whole == null || frac == null) return null;
      return ReceiptAmount(whole * 1000 + frac, hasDecimals: true, end: end);
    }
    // Otherwise `tail` of 3 digits is a thousands grouping ("1.234",
    // "1.234.567"): require matching separator and 1–3 leading digits.
    if (headSep != null && headSep != lastSepChar) return null;
    if (headSep == null && head.length > 3) return null;
    // "0,125" is a weight, not a thousand grouping.
    if (headDigits == '0') return null;
    final String joined = '$headDigits$tail';
    if (joined.length > maxIntDigits) return null;
    final int? whole = int.tryParse(joined);
    if (whole == null) return null;
    return ReceiptAmount(whole * scale, hasDecimals: false, end: end);
  }
  return null;
}

int _lastSeparator(String token) {
  final int dot = token.lastIndexOf('.');
  final int comma = token.lastIndexOf(',');
  return dot > comma ? dot : comma;
}
