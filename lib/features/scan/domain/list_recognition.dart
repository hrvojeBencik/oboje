import 'list_word_fixer.dart';
import 'recognized_line.dart';

/// Turns the passes of `TextRecognizer.recognizeList` into one line per
/// written line, with the best reading of each.
///
/// The pass that reads most like a shopping list (most grocery words, then
/// the recogniser's confidence) is the base. Each of its lines takes the
/// reading, from any pass that saw the same spot on the photo, that has
/// the most grocery words; on a tie the base pass's own reading stays. A
/// line only another pass found is added when it holds a grocery word.
abstract final class ListRecognition {
  static List<RecognizedLine> resolve(List<RecognizedLine> raw) {
    if (raw.isEmpty) return const <RecognizedLine>[];
    final Map<int, List<RecognizedLine>> passes = <int, List<RecognizedLine>>{};
    for (final RecognizedLine line in raw) {
      (passes[line.pass] ??= <RecognizedLine>[]).add(line);
    }
    final List<int> order = passes.keys.toList()..sort();
    int base = order.first;
    double baseScore = double.negativeInfinity;
    for (final int pass in order) {
      final double s = _passScore(passes[pass]!);
      if (s > baseScore) {
        baseScore = s;
        base = pass;
      }
    }
    final List<RecognizedLine> baseLines = passes[base]!;
    final List<RecognizedLine> others = <RecognizedLine>[
      for (final int pass in order)
        if (pass != base) ...passes[pass]!,
    ];

    final Set<RecognizedLine> used = <RecognizedLine>{};
    final List<RecognizedLine> out = <RecognizedLine>[];
    for (final RecognizedLine line in baseLines) {
      final List<String> pool = <String>[..._readings(line)];
      if (line.hasBox) {
        for (final RecognizedLine other in others) {
          if (!_samePlace(line, other)) continue;
          used.add(other);
          pool.addAll(_readings(other));
        }
      }
      out.add(line.withText(_best(pool)));
    }

    // Lines the base pass missed altogether.
    final List<RecognizedLine> extra = <RecognizedLine>[];
    for (final RecognizedLine other in others) {
      if (used.contains(other) || !other.hasBox) continue;
      if (out.any((RecognizedLine l) => _samePlace(l, other))) continue;
      if (extra.any((RecognizedLine l) => _samePlace(l, other))) continue;
      final String text = _best(_readings(other));
      if (ListWordFixer.score(text) < 3) continue;
      extra.add(other.withText(text));
    }
    if (extra.isEmpty) return out;
    // Slot each one in by its height on the page.
    for (final RecognizedLine line in extra) {
      int at = out.indexWhere(
        (RecognizedLine l) => l.hasBox && l.centerY > line.centerY,
      );
      if (at < 0) at = out.length;
      out.insert(at, line);
    }
    return out;
  }

  static List<String> _readings(RecognizedLine line) => <String>[
    line.text,
    for (final String c in line.candidates)
      if (c != line.text) c,
  ];

  static String _best(List<String> pool) {
    String best = pool.first;
    double bestScore = ListWordFixer.score(best);
    for (final String reading in pool.skip(1)) {
      final double s = ListWordFixer.score(reading);
      if (s > bestScore) {
        best = reading;
        bestScore = s;
      }
    }
    return best;
  }

  static double _passScore(List<RecognizedLine> lines) {
    double words = 0;
    double confidence = 0;
    for (final RecognizedLine line in lines) {
      double top = double.negativeInfinity;
      for (final String r in _readings(line)) {
        final double s = ListWordFixer.score(r);
        if (s > top) top = s;
      }
      words += top;
      confidence += line.confidence ?? 0.5;
    }
    // Grocery words decide; confidence only breaks near-ties.
    return words + confidence * 0.25;
  }

  /// Whether [a] and [b] are the same written line: most of the shorter
  /// one's height is shared and they overlap sideways.
  static bool _samePlace(RecognizedLine a, RecognizedLine b) {
    if (!a.hasBox || !b.hasBox) return false;
    final double vertical =
        (a.bottom < b.bottom ? a.bottom : b.bottom) -
        (a.top > b.top ? a.top : b.top);
    final double shorter = a.height < b.height ? a.height : b.height;
    if (vertical <= shorter * 0.5) return false;
    final double aRight = a.left + a.width;
    final double bRight = b.left + b.width;
    final double horizontal =
        (aRight < bRight ? aRight : bRight) -
        (a.left > b.left ? a.left : b.left);
    return horizontal > 0;
  }
}
