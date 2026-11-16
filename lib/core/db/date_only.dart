/// Calendar-date (Postgres `date`) conversion, free of any time zone.
///
/// A `date` column has no time and no zone. The local calendar day the user
/// picked must reach the server (and the partner) unchanged, so these helpers
/// only ever look at the year/month/day fields and never call `toUtc()` or
/// `toLocal()`.
library;

/// Formats a calendar date as `yyyy-MM-dd`.
String formatDateOnly(int year, int month, int day) {
  final y = year.toString().padLeft(4, '0');
  final m = month.toString().padLeft(2, '0');
  final d = day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Parses the leading `yyyy-MM-dd` of [text] (any time suffix is ignored).
({int year, int month, int day}) parseDateOnly(String text) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(text);
  if (match == null) {
    throw FormatException('Not a yyyy-MM-dd date', text);
  }
  return (
    year: int.parse(match.group(1)!),
    month: int.parse(match.group(2)!),
    day: int.parse(match.group(3)!),
  );
}

/// Serialises [value] using its own year/month/day fields, with no zone
/// conversion.
String dateOnlyToJson(DateTime value) =>
    formatDateOnly(value.year, value.month, value.day);

/// Reads a `date` value as local midnight of the same year/month/day.
DateTime dateOnlyFromJson(String text) {
  final parts = parseDateOnly(text);
  return DateTime(parts.year, parts.month, parts.day);
}

/// Normalises any [DateTime] (local or UTC, with or without a time of day)
/// to a date-only value: local midnight of its own year/month/day. Every
/// date-only value in the app must have this shape.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);
