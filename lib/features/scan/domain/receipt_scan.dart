/// What [ReceiptParser] found on a receipt. Either field is null when the
/// photo did not show it; [confidence] is 0..1 for the total (and a little
/// for the date).
class ReceiptScan {
  const ReceiptScan({
    this.totalCents,
    this.parsedMinor,
    this.currencyDigits = 2,
    this.date,
    this.confidence = 0,
  });

  /// The final total in hundredths of the receipt's currency (when parsed
  /// with 2 decimals, or rescaled to hundredths).
  final int? totalCents;

  /// The final total in the minor units of [currencyDigits] as parsed directly
  /// by [ReceiptParser.parse], preserving 3-decimal precision (e.g. KWD) and
  /// large 0-decimal totals (e.g. VND/KRW).
  final int? parsedMinor;

  /// Number of decimal digits used when parsing this receipt (0, 2, or 3).
  final int currencyDigits;

  /// The purchase day (time of day is dropped), never in the future.
  final DateTime? date;
  final double confidence;

  /// The total in the minor units of a currency with [digits] decimals
  /// (0 for JPY, 2 for EUR, 3 for KWD). When [digits] matches
  /// [currencyDigits], returns [parsedMinor] directly without precision loss;
  /// otherwise rescales without currency conversion.
  int? totalMinor(int digits) {
    final int? raw = parsedMinor;
    if (raw != null) {
      if (digits == currencyDigits) return raw;
      return _rescale(raw, fromDigits: currencyDigits, toDigits: digits);
    }
    final int? cents = totalCents;
    if (cents == null) return null;
    return _rescale(cents, fromDigits: 2, toDigits: digits);
  }

  static int _rescale(
    int value, {
    required int fromDigits,
    required int toDigits,
  }) {
    if (fromDigits == toDigits) return value;
    final int diff = toDigits - fromDigits;
    if (diff > 0) {
      int factor = 1;
      for (int i = 0; i < diff; i++) {
        factor *= 10;
      }
      return value * factor;
    }
    int divisor = 1;
    for (int i = 0; i < -diff; i++) {
      divisor *= 10;
    }
    return (value / divisor).round();
  }

  bool get foundTotal => parsedMinor != null || totalCents != null;
  bool get foundAnything => foundTotal || date != null;

  @override
  String toString() =>
      'ReceiptScan(total: ${parsedMinor ?? totalCents}, digits: $currencyDigits, date: $date, confidence: $confidence)';
}
