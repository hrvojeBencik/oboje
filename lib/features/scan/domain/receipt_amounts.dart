/// A number found in a line of receipt text, as hundredths.
class ReceiptAmount {
  const ReceiptAmount(this.cents, {required this.hasDecimals, this.end = 0});

  final int cents;

  /// Whether the number was written with decimals ("12,50") rather than a
  /// bare integer ("12").
  final bool hasDecimals;

  /// Offset of the end of the number in the line it came from.
  final int end;
}

final RegExp _numberToken = RegExp(r'\d[\d.,]*\d|\d');

/// Largest amount a receipt total can plausibly be (1,000,000.00).
const int kMaxReceiptCents = 100000000;

/// Every amount in [text], in order. Understands "1.234,56", "1,234.56",
/// "1 234,56", "12,50" and "12.50"; skips percentages ("25%") and numbers
/// that are clearly not money (long digit runs such as card numbers).
List<ReceiptAmount> findAmounts(String text) {
  final List<RegExpMatch> matches = _numberToken.allMatches(text).toList();
  final List<ReceiptAmount> out = <ReceiptAmount>[];
  for (int i = 0; i < matches.length; i++) {
    int end = matches[i].end;
    String token = matches[i].group(0)!;
    // "1 234,56": a one to three digit group, a space, then exactly three
    // digits (and optional decimals).
    while (i + 1 < matches.length) {
      final RegExpMatch next = matches[i + 1];
      final String nextToken = next.group(0)!;
      if (next.start == end + 1 &&
          text[end] == ' ' &&
          RegExp(r'^\d{1,3}$').hasMatch(token) &&
          RegExp(r'^\d{3}(?:[.,]\d{1,2})?$').hasMatch(nextToken)) {
        token = '$token$nextToken';
        end = next.end;
        i++;
      } else {
        break;
      }
    }
    final String after = end < text.length
        ? text.substring(end).trimLeft()
        : '';
    if (after.startsWith('%')) continue;
    final ReceiptAmount? amount = _parse(token, end);
    if (amount != null) out.add(amount);
  }
  return out;
}

ReceiptAmount? _parse(String token, int end) {
  final int lastSep = _lastSeparator(token);
  if (lastSep == -1) {
    if (token.length > 7) return null;
    final int? whole = int.tryParse(token);
    if (whole == null) return null;
    return ReceiptAmount(whole * 100, hasDecimals: false, end: end);
  }
  final String tail = token.substring(lastSep + 1);
  final String head = token.substring(0, lastSep);
  final String headDigits = head.replaceAll(RegExp(r'[.,]'), '');
  if (headDigits.isEmpty || headDigits.length > 7) return null;
  if (tail.length == 1 || tail.length == 2) {
    final int? whole = int.tryParse(headDigits);
    final int? frac = int.tryParse(tail.padRight(2, '0'));
    if (whole == null || frac == null) return null;
    return ReceiptAmount(whole * 100 + frac, hasDecimals: true, end: end);
  }
  if (tail.length == 3) {
    // "0,125" is a weight, "1.234" is a thousand grouping.
    if (headDigits == '0') return null;
    final int? whole = int.tryParse('$headDigits$tail');
    if (whole == null) return null;
    return ReceiptAmount(whole * 100, hasDecimals: false, end: end);
  }
  return null;
}

int _lastSeparator(String token) {
  final int dot = token.lastIndexOf('.');
  final int comma = token.lastIndexOf(',');
  return dot > comma ? dot : comma;
}
