import 'recognized_line.dart';
import 'text_fold.dart';

/// One visual row of a receipt: the recognised lines that sit at the same
/// height (a product name on the left and its price on the right come back
/// from the recogniser as separate lines), joined left to right.
class ReceiptRow {
  ReceiptRow(this.text, this.relativeY, this.index)
    : folded = foldForMatching(text);

  final String text;

  /// [text] upper-cased and without accents, for keyword matching.
  final String folded;

  /// 0 (top of the text) .. 1 (bottom of the text).
  final double relativeY;

  /// Position in reading order.
  final int index;
}

/// Groups [lines] into [ReceiptRow]s. Without boxes every line is a row of
/// its own.
List<ReceiptRow> groupReceiptRows(List<RecognizedLine> lines) {
  final List<RecognizedLine> clean = <RecognizedLine>[
    for (final RecognizedLine l in lines)
      if (l.text.trim().isNotEmpty) l,
  ];
  if (clean.isEmpty) return <ReceiptRow>[];
  final bool geometry = clean.every((RecognizedLine l) => l.hasBox);
  if (!geometry) {
    return <ReceiptRow>[
      for (int i = 0; i < clean.length; i++)
        ReceiptRow(
          clean[i].text.trim(),
          clean.length == 1 ? 1 : i / (clean.length - 1),
          i,
        ),
    ];
  }

  final List<RecognizedLine> sorted = List<RecognizedLine>.of(clean)
    ..sort(
      (RecognizedLine a, RecognizedLine b) => a.centerY.compareTo(b.centerY),
    );
  final List<List<RecognizedLine>> groups = <List<RecognizedLine>>[];
  for (final RecognizedLine line in sorted) {
    if (groups.isNotEmpty && _sameRow(groups.last.first, line)) {
      groups.last.add(line);
    } else {
      groups.add(<RecognizedLine>[line]);
    }
  }
  final double minTop = sorted
      .map((RecognizedLine l) => l.top)
      .reduce((double a, double b) => a < b ? a : b);
  final double maxBottom = sorted
      .map((RecognizedLine l) => l.bottom)
      .reduce((double a, double b) => a > b ? a : b);
  final double span = maxBottom - minTop;
  final List<ReceiptRow> rows = <ReceiptRow>[];
  for (final List<RecognizedLine> group in groups) {
    group.sort(
      (RecognizedLine a, RecognizedLine b) => a.left.compareTo(b.left),
    );
    final double cy =
        group.map((RecognizedLine l) => l.centerY).reduce((a, b) => a + b) /
        group.length;
    rows.add(
      ReceiptRow(
        group.map((RecognizedLine l) => l.text.trim()).join(' '),
        span <= 0 ? 1 : ((cy - minTop) / span).clamp(0.0, 1.0),
        rows.length,
      ),
    );
  }
  return rows;
}

/// Whether [line] sits on the same visual row as [anchor]: their vertical
/// extents overlap by more than half of the shorter one.
bool _sameRow(RecognizedLine anchor, RecognizedLine line) {
  final double top = anchor.top > line.top ? anchor.top : line.top;
  final double bottom = anchor.bottom < line.bottom
      ? anchor.bottom
      : line.bottom;
  final double overlap = bottom - top;
  final double shorter = anchor.height < line.height
      ? anchor.height
      : line.height;
  return overlap > shorter * 0.5;
}
