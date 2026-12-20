import 'grocery_lexicon.dart';
import 'text_fold.dart';

final RegExp _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);
final RegExp _latinOnly = RegExp(r'^[\p{Script=Latin}\p{N}]+$', unicode: true);
final RegExp _hasDigit = RegExp(r'\d');
final RegExp _innerUpper = RegExp(r'^.+\p{Lu}', unicode: true);
final RegExp _quantity = RegExp(
  r'^\d+(kg|g|gr|l|ml|dl|kom|x|pcs|pak)$',
  caseSensitive: false,
);
final RegExp _allUpper = RegExp(r'^\p{Lu}+$', unicode: true);

/// How well a word matches [GroceryLexicon].
enum WordMatch { none, fuzzy, inflected, exact }

/// Repairs the words of a handwritten shopping list item against
/// [GroceryLexicon], and scores readings so the best one can be chosen.
///
/// Careful by design: a word is only changed when it is clearly a misread
/// grocery word. Exact matches get their missing diacritics back ("secer"
/// -> "šećer"); a word one letter off a known word of five letters or more
/// is repaired ("paradajs" -> "paradajz"), two letters off from seven
/// letters on ("jabulee" -> "jabuke"); a garbled short word ("jQja", "m1eko") is repaired at
/// one letter. Inflected forms ("krumpira" from "krumpir") are kept as
/// written, and Cyrillic is never rewritten into Latin.
abstract final class ListWordFixer {
  /// [item] with its words repaired.
  static String fix(String item) => item.replaceAllMapped(_word, (Match m) {
    final String token = m.group(0)!;
    return _fixWord(token) ?? token;
  });

  /// A score for one reading of a line: higher when more of its words are
  /// grocery words. Used to choose between the recogniser's readings.
  static double score(String text) {
    double total = 0;
    for (final Match m in _word.allMatches(text)) {
      final String token = m.group(0)!;
      if (_hasDigit.hasMatch(token) && !_isGarbled(token)) continue;
      switch (match(token).$1) {
        case WordMatch.exact:
          total += 3;
        case WordMatch.inflected:
          total += 2;
        case WordMatch.fuzzy:
          total += 1;
        case WordMatch.none:
          // A garbled word ("jQja") is a misreading: count it against.
          if (_isGarbled(token)) total -= 1;
      }
    }
    return total;
  }

  /// How [token] matches the lexicon, and the lexicon word it matches.
  static (WordMatch, String?) match(String token) {
    final String folded = foldForMatching(token);
    if (folded.length < 2) return (WordMatch.none, null);
    final String? exact = GroceryLexicon.words[folded];
    if (exact != null) return (WordMatch.exact, exact);
    if (_isInflection(folded)) return (WordMatch.inflected, null);
    final int budget = _budget(token, folded.length);
    if (budget == 0) return (WordMatch.none, null);
    String? best;
    int bestDistance = budget;
    bool tie = false;
    for (
      int len = folded.length - budget;
      len <= folded.length + budget;
      len++
    ) {
      for (final String key
          in GroceryLexicon.byLength[len] ?? const <String>[]) {
        final int d = _distance(folded, key, bestDistance);
        if (d > bestDistance) continue;
        if (best == null || d < bestDistance) {
          bestDistance = d;
          best = key;
          tie = false;
        } else if (key != best) {
          tie = true;
        }
      }
    }
    if (best == null || tie) {
      return (WordMatch.none, null);
    }
    return (WordMatch.fuzzy, GroceryLexicon.words[best]);
  }

  static String? _fixWord(String token) {
    // Cyrillic words are scored, never rewritten into Latin.
    if (!_latinOnly.hasMatch(token)) return null;
    final (WordMatch kind, String? word) = match(token);
    if (word == null) return null;
    if (kind == WordMatch.exact) {
      // Same letters: the lexicon's spelling puts back diacritics the hand
      // left out ("secer") and drops ones the recogniser made up
      // ("mlíjeko"), in the writer's case.
      if (token.toLowerCase() == word.toLowerCase()) return null;
      return _withCase(word, token);
    }
    if (kind == WordMatch.fuzzy) return _withCase(word, token);
    return null;
  }

  /// Edits allowed to reach a lexicon word.
  static int _budget(String token, int length) {
    if (_isGarbled(token)) return length >= 3 ? 1 : 0;
    if (length >= 7) return 2;
    if (length >= 5) return 1;
    return 0;
  }

  /// A recogniser artefact rather than a word: a digit or a capital inside
  /// letters ("m1eko", "jQja").
  static bool _isGarbled(String token) {
    final bool letters = RegExp(r'\p{L}', unicode: true).hasMatch(token);
    if (!letters) return false;
    // A quantity with its unit ("2kg", "500g", "1l") is not garbled.
    if (_quantity.hasMatch(token)) return false;
    if (_hasDigit.hasMatch(token)) return true;
    return !_allUpper.hasMatch(token) && _innerUpper.hasMatch(token);
  }

  static const List<String> _endings = <String>[
    'A',
    'E',
    'I',
    'U',
    'O',
    'OM',
    'EM',
    'IMA',
    'AMA',
    'OVA',
    'EVA',
    'S',
    'ES',
  ];

  /// A known word with a grammatical ending ("krumpira", "jabukama").
  static bool _isInflection(String folded) {
    for (final String ending in _endings) {
      if (folded.length - ending.length < 3) continue;
      if (!folded.endsWith(ending)) continue;
      final String stem = folded.substring(0, folded.length - ending.length);
      if (GroceryLexicon.words.containsKey(stem)) return true;
      // "jabuke" -> "jabuka": swap the ending.
      for (final String other in _endings) {
        if (GroceryLexicon.words.containsKey('$stem$other')) return true;
      }
    }
    return false;
  }

  static String _withCase(String word, String like) {
    if (_allUpper.hasMatch(like) && like.length > 1) return word.toUpperCase();
    final String first = String.fromCharCode(like.runes.first);
    if (first != first.toLowerCase()) {
      return word[0].toUpperCase() + word.substring(1);
    }
    return word;
  }

  /// Optimal string alignment distance, or `limit + 1` as soon as it is
  /// known to be over [limit].
  static int _distance(String a, String b, int limit) {
    final int n = a.length;
    final int m = b.length;
    if ((n - m).abs() > limit) return limit + 1;
    List<int> prev2 = List<int>.filled(m + 1, 0);
    List<int> prev = List<int>.generate(m + 1, (int j) => j);
    List<int> cur = List<int>.filled(m + 1, 0);
    for (int i = 1; i <= n; i++) {
      cur[0] = i;
      int rowMin = cur[0];
      for (int j = 1; j <= m; j++) {
        final int cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        int v = prev[j] + 1;
        if (cur[j - 1] + 1 < v) v = cur[j - 1] + 1;
        if (prev[j - 1] + cost < v) v = prev[j - 1] + cost;
        if (i > 1 &&
            j > 1 &&
            a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1) &&
            prev2[j - 2] + 1 < v) {
          v = prev2[j - 2] + 1;
        }
        cur[j] = v;
        if (v < rowMin) rowMin = v;
      }
      if (rowMin > limit) return limit + 1;
      final List<int> t = prev2;
      prev2 = prev;
      prev = cur;
      cur = t;
    }
    return prev[m] > limit ? limit + 1 : prev[m];
  }
}
