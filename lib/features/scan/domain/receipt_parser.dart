import 'receipt_amounts.dart';
import 'receipt_dates.dart';
import 'receipt_keywords.dart';
import 'receipt_rows.dart';
import 'receipt_scan.dart';
import 'recognized_line.dart';

final RegExp _strong = anyPhrase(kStrongTotalPhrases, kStrongTotalLookalikes);
final RegExp _weak = anyPhrase(kWeakTotalPhrases);
final RegExp _never = anyPhrase(kNeverTotalPhrases, kNeverTotalLookalikes);
final RegExp _tax = anyPhrase(kTaxPhrases, kTaxLookalikes);
final RegExp _taxIncluded = anyPhrase(kTaxIncludedPhrases);
final RegExp _legacy = anyPhrase(kLegacyCurrencyPhrases);
final RegExp _currencyNoise = RegExp(
  r'(EUR|RSD|DIN|DINARA|KM|KN|HRK|USD|GBP|CHF|TL|BAM|[€$£₺]|[:=*])',
);

enum _Tier { legacy, weak, strong }

class _Candidate {
  _Candidate(this.tier, this.minor, this.index);

  final _Tier tier;
  final int minor;
  final int index;
}

/// Reads the final total and the date from the text of a receipt photo.
/// Pure Dart: feed it the lines the platform recogniser found.
///
/// The total is the amount on (or right under) a row with a total keyword
/// ("UKUPNO", "ZA PLATITI", "SUMME", "TOTALE", "IMPORTE", "TOPLAM", ...),
/// ignoring sub-totals, VAT rows, cash given and change. A strong keyword
/// ("ZA PLATITI") beats a weak one ("UKUPNO", "TOTAL"); among weak ones the
/// biggest wins. Without a keyword the biggest plausible amount in the lower
/// half of the text is used, with low confidence.
abstract final class ReceiptParser {
  static ReceiptScan parse(
    List<RecognizedLine> lines, {
    DateTime? today,
    int currencyDigits = 2,
  }) {
    final List<ReceiptRow> rows = groupReceiptRows(lines);
    if (rows.isEmpty) return const ReceiptScan();
    final DateTime now = today ?? DateTime.now();
    final DateTime? date = findReceiptDate(rows, now);

    final _Candidate? keyed = _keywordTotal(
      rows,
      currencyDigits: currencyDigits,
    );
    int? total;
    double confidence = 0;
    if (keyed != null) {
      total = keyed.minor;
      confidence = keyed.tier == _Tier.strong
          ? 0.9
          : keyed.tier == _Tier.weak
          ? 0.75
          : 0.5;
    } else {
      total = _fallbackTotal(rows, currencyDigits: currencyDigits);
      if (total != null) confidence = 0.4;
    }
    if (date != null) confidence = confidence == 0 ? 0.1 : confidence + 0.05;
    return ReceiptScan(
      totalCents: total == null
          ? null
          : _toCents(total, currencyDigits: currencyDigits),
      parsedMinor: total,
      currencyDigits: currencyDigits,
      date: date,
      confidence: confidence,
    );
  }

  static int _toCents(int minor, {required int currencyDigits}) =>
      switch (currencyDigits) {
        0 => minor * 100,
        3 => (minor / 10).round(),
        _ => minor,
      };

  static _Candidate? _keywordTotal(
    List<ReceiptRow> rows, {
    required int currencyDigits,
  }) {
    final List<_Candidate> candidates = <_Candidate>[];
    for (final ReceiptRow row in rows) {
      final bool isStrong = _strong.hasMatch(row.folded);
      if (!isStrong && !_weak.hasMatch(row.folded)) continue;
      if (_never.hasMatch(row.folded)) continue;
      if (_tax.hasMatch(row.folded) && !_taxIncluded.hasMatch(row.folded)) {
        continue;
      }
      final ReceiptAmount? amount = _amountFor(
        rows,
        row,
        isStrong,
        currencyDigits: currencyDigits,
      );
      if (amount == null ||
          !_plausible(amount.minor, currencyDigits: currencyDigits)) {
        continue;
      }
      final bool legacy = _legacy.hasMatch(row.folded);
      candidates.add(
        _Candidate(
          legacy
              ? _Tier.legacy
              : isStrong
              ? _Tier.strong
              : _Tier.weak,
          amount.minor,
          row.index,
        ),
      );
    }
    if (candidates.isEmpty) return null;
    for (final _Tier tier in <_Tier>[_Tier.strong, _Tier.weak, _Tier.legacy]) {
      final List<_Candidate> inTier = <_Candidate>[
        for (final _Candidate c in candidates)
          if (c.tier == tier) c,
      ];
      if (inTier.isEmpty) continue;
      if (tier == _Tier.strong) return inTier.last;
      _Candidate best = inTier.first;
      for (final _Candidate c in inTier) {
        if (c.minor >= best.minor) best = c;
      }
      return best;
    }
    return null;
  }

  /// The amount belonging to the keyword row: the rightmost amount after the
  /// keyword (so multi-column "net | tax | gross" rows pick gross), else any
  /// on the row, else one on a row right below that holds nothing but an
  /// amount.
  static ReceiptAmount? _amountFor(
    List<ReceiptRow> rows,
    ReceiptRow row,
    bool isStrong, {
    required int currencyDigits,
  }) {
    final RegExp keyword = isStrong ? _strong : _weak;
    final RegExpMatch? match = keyword.firstMatch(row.folded);
    final List<ReceiptAmount> all = findAmounts(
      row.text,
      currencyDigits: currencyDigits,
    );
    // Positions in the folded text match the original: folding is 1:1
    // except for the sharp s, which only shifts later offsets by one.
    final int keywordEnd = match?.end ?? 0;
    final List<ReceiptAmount> after = <ReceiptAmount>[
      for (final ReceiptAmount a in all)
        if (a.end >= keywordEnd) a,
    ];
    for (final List<ReceiptAmount> pool in <List<ReceiptAmount>>[after, all]) {
      for (int i = pool.length - 1; i >= 0; i--) {
        if (pool[i].hasDecimals) return pool[i];
      }
    }
    if (after.isNotEmpty) return after.last;
    if (all.isNotEmpty) return all.last;
    for (int step = 1; step <= 2; step++) {
      final int i = row.index + step;
      if (i >= rows.length) break;
      final ReceiptRow next = rows[i];
      if (_onlyAmount(next.folded)) {
        final List<ReceiptAmount> found = findAmounts(
          next.text,
          currencyDigits: currencyDigits,
        );
        if (found.isNotEmpty) return found.last;
      }
    }
    return null;
  }

  static bool _onlyAmount(String folded) {
    final String rest = folded
        .replaceAll(RegExp(r'\d[\d.,\s]*'), '')
        .replaceAll(_currencyNoise, '')
        .replaceAll(RegExp(r'[\s()-]'), '');
    return rest.isEmpty;
  }

  static int? _fallbackTotal(
    List<ReceiptRow> rows, {
    required int currencyDigits,
  }) {
    int? best;
    for (final ReceiptRow row in rows) {
      if (row.relativeY < 0.5) continue;
      if (_never.hasMatch(row.folded)) continue;
      if (_tax.hasMatch(row.folded)) continue;
      for (final ReceiptAmount a in findAmounts(
        row.text,
        currencyDigits: currencyDigits,
      )) {
        if (currencyDigits > 0 && !a.hasDecimals) continue;
        if (!_plausible(a.minor, currencyDigits: currencyDigits)) continue;
        if (best == null || a.minor > best) best = a.minor;
      }
    }
    return best;
  }

  static bool _plausible(int minor, {required int currencyDigits}) =>
      minor > 0 && minor < maxReceiptMinor(currencyDigits);
}
