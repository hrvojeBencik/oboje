import 'recognized_line.dart';
import 'text_fold.dart';

final RegExp _leadingMarks = RegExp(r'^[\s\-–—•·*+>▪◦○●■□☐☑☒✓✔✗✘~_|]+');
final RegExp _checkbox = RegExp(r'^[\[(]\s*[xX✓✔]?\s*[\])]\s*');
final RegExp _numbering = RegExp(r'^\d{1,2}\s*[.)\]:]\s+');
final RegExp _trailingNoise = RegExp(r'[\s.,;:\-–—_|~*]+$');
final RegExp _hasLetter = RegExp(r'\p{L}', unicode: true);
final RegExp _startsLower = RegExp(r'^\p{Ll}', unicode: true);
final RegExp _hyphenEnd = RegExp(r'\p{L}-\s*$', unicode: true);
final RegExp _openEnd = RegExp(
  r'\s(i|and|und|y|e|et|ve|ili|oder|ou)\s*$',
  caseSensitive: false,
);

/// Headings people write above a list; dropped when they are the whole line.
const Set<String> _headings = <String>{
  'POPIS',
  'POPIS ZA KUPNJU',
  'POPIS ZA TRGOVINU',
  'KUPOVINA',
  'SHOPPING LIST',
  'SHOPPING',
  'GROCERIES',
  'TO BUY',
  'EINKAUFSLISTE',
  'EINKAUF',
  'LISTA DE LA COMPRA',
  'LISTA DE COMPRAS',
  'LISTA DELLA SPESA',
  'LISTA SPESA',
  'SPESA',
  'LISTE DE COURSES',
  'COURSES',
  'ALISVERIS LISTESI',
  'ALISVERIS',
};

class _Cleaned {
  const _Cleaned(
    this.text, {
    required this.marked,
    required this.hyphen,
    required this.open,
  });

  final String text;

  /// The line ended in a hyphen (a word split over two lines).
  final bool hyphen;

  /// The line ended in a conjunction ("kruh i"), so more follows.
  final bool open;

  /// Whether the line started with a bullet, checkbox or number.
  final bool marked;
}

/// Turns the lines recognised on a photo of a paper list into one item per
/// line: strips bullets, checkboxes, dashes and numbering, keeps quantities
/// ("2 kg flour"), drops noise and the list's own heading
/// (a known word, the name of the list, or a title above bulleted lines). A line is joined
/// to the one before only when that is very safe: the earlier one ends in a
/// hyphen or a conjunction and the next starts in lower case.
abstract final class ListTextParser {
  static List<String> parse(List<RecognizedLine> lines, {String? listName}) {
    final List<_Cleaned> cleaned = <_Cleaned>[];
    final String? name = listName == null || listName.trim().isEmpty
        ? null
        : _headingKey(listName);
    for (final RecognizedLine line in lines) {
      final String raw = line.text.trim();
      if (raw.isEmpty) continue;
      final _Cleaned? c = _clean(raw);
      if (c == null) continue;
      final String key = _headingKey(c.text);
      if (_headings.contains(key) || (name != null && key == name)) continue;
      cleaned.add(c);
    }
    // An unmarked first line above bulleted ones is a title ("Za kupovinu").
    if (cleaned.length >= 4 && !cleaned.first.marked) {
      final int marked = cleaned.where((_Cleaned c) => c.marked).length;
      if (marked * 3 >= (cleaned.length - 1) * 2) cleaned.removeAt(0);
    }
    final List<String> items = <String>[];
    bool previousOpen = false;
    bool previousHyphen = false;
    for (final _Cleaned c in cleaned) {
      final bool continuation =
          items.isNotEmpty &&
          !c.marked &&
          _startsLower.hasMatch(c.text) &&
          previousOpen;
      if (continuation) {
        final String last = items.removeLast();
        items.add(previousHyphen ? '$last${c.text}' : '$last ${c.text}');
      } else {
        items.add(c.text);
      }
      previousOpen = c.hyphen || c.open;
      previousHyphen = c.hyphen;
    }
    return <String>[
      for (final String item in items)
        if (_hasLetter.hasMatch(item) && item.runes.length > 1)
          item.replaceFirst(RegExp(r'[-\s]+$'), ''),
    ];
  }

  static String _headingKey(String text) =>
      foldForMatching(text)
          .replaceAll(RegExp(r'[^A-Z0-9 ]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

  static _Cleaned? _clean(String raw) {
    String text = raw;
    bool marked = false;
    for (final RegExp mark in <RegExp>[_leadingMarks, _checkbox, _numbering]) {
      final String stripped = text.replaceFirst(mark, '');
      if (stripped != text) {
        marked = true;
        text = stripped;
      }
    }
    // A bullet may be followed by a checkbox or a number ("- [ ] milk").
    text = text.replaceFirst(_checkbox, '').replaceFirst(_leadingMarks, '');
    text = text.replaceAll(_trailingNoise, '');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty || !_hasLetter.hasMatch(text)) return null;
    return _Cleaned(
      text,
      marked: marked,
      hyphen: _hyphenEnd.hasMatch(raw),
      open: _openEnd.hasMatch(raw),
    );
  }
}
