import 'receipt_rows.dart';

final RegExp _dayFirst = RegExp(
  r'(?<!\d)(\d{1,2})\s?[./-]\s?(\d{1,2})\s?[./-]\s?(\d{4}|\d{2})(?!\d)',
);
final RegExp _yearFirst = RegExp(
  r'(?<!\d)(\d{4})\s?[./-]\s?(\d{1,2})\s?[./-]\s?(\d{1,2})(?!\d)',
);
final RegExp _time = RegExp(r'(?<!\d)\d{1,2}:\d{2}(?::\d{2})?(?!\d)');
final RegExp _dateWord = RegExp(
  r'(?<![A-Z])(DATUM|DATE|DATA|FECHA|TARIH|DATO)(?![A-Z])',
);

/// The purchase date on a receipt: dd.mm.yyyy, dd.mm.yy, dd/mm/yyyy,
/// dd-mm-yyyy or yyyy-mm-dd, optionally followed by a time. Impossible dates
/// and dates after [today] are ignored. When several dates are found the one
/// on a row with a time or a "date" word wins, otherwise the first.
DateTime? findReceiptDate(List<ReceiptRow> rows, DateTime today) {
  final DateTime day = DateTime(today.year, today.month, today.day);
  DateTime? first;
  for (final ReceiptRow row in rows) {
    final List<DateTime> found = _datesIn(row.text, day);
    if (found.isEmpty) continue;
    first ??= found.first;
    if (_time.hasMatch(row.text) || _dateWord.hasMatch(row.folded)) {
      return found.first;
    }
  }
  return first;
}

List<DateTime> _datesIn(String text, DateTime today) {
  final List<DateTime> out = <DateTime>[];
  for (final RegExpMatch m in _yearFirst.allMatches(text)) {
    final DateTime? d = _build(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      today,
    );
    if (d != null) out.add(d);
  }
  for (final RegExpMatch m in _dayFirst.allMatches(text)) {
    final int a = int.parse(m.group(1)!);
    final int b = int.parse(m.group(2)!);
    final String yearText = m.group(3)!;
    final int year = yearText.length == 2
        ? 2000 + int.parse(yearText)
        : int.parse(yearText);
    // Day first everywhere the app is used; a second number above 12 can
    // only be a day, so that one is month first (US style).
    final DateTime? d = (b > 12 && a <= 12)
        ? _build(year, a, b, today)
        : _build(year, b, a, today);
    if (d != null) out.add(d);
  }
  return out;
}

DateTime? _build(int year, int month, int day, DateTime today) {
  if (year < 2000 || month < 1 || month > 12 || day < 1 || day > 31) {
    return null;
  }
  final DateTime d = DateTime(year, month, day);
  if (d.month != month || d.day != day) return null;
  if (d.isAfter(today)) return null;
  return d;
}
