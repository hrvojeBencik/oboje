/// What [ReceiptParser] found on a receipt. Either field is null when the
/// photo did not show it; [confidence] is 0..1 for the total (and a little
/// for the date).
class ReceiptScan {
  const ReceiptScan({this.totalCents, this.date, this.confidence = 0});

  /// The final total in hundredths of the receipt's currency.
  final int? totalCents;

  /// The purchase day (time of day is dropped), never in the future.
  final DateTime? date;
  final double confidence;

  /// The total in the minor units of a currency with [digits] decimals
  /// (0 for JPY, 2 for EUR, 3 for KWD). The receipt's own currency is not
  /// converted: the number is simply rescaled.
  int? totalMinor(int digits) {
    final int? cents = totalCents;
    if (cents == null) return null;
    return switch (digits) {
      0 => (cents / 100).round(),
      3 => cents * 10,
      _ => cents,
    };
  }

  bool get foundTotal => totalCents != null;
  bool get foundAnything => totalCents != null || date != null;

  @override
  String toString() =>
      'ReceiptScan(total: $totalCents, date: $date, confidence: $confidence)';
}
