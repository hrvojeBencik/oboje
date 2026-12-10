import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/util/locale_case.dart';

String _resolvedLocale(BuildContext context) {
  final String locale = Localizations.localeOf(context).toString();
  return DateFormat.localeExists(locale) ? locale : 'en';
}

/// Standalone localized month name (e.g. `"November"`, `"Studeni"`),
/// capitalized with locale-aware casing.
String formatRecapMonth(BuildContext context, DateTime month) {
  final String locale = _resolvedLocale(context);
  final String raw = DateFormat('LLLL', locale).format(month);
  if (raw.isEmpty) return raw;
  return upperCase(raw[0], languageCode: locale) + raw.substring(1);
}

/// Inclusive day range inside a month (e.g. `"9–15 Nov"` or `"9 Nov"` when
/// [start] and [end] are the same day).
String formatRecapWeekRange(
  BuildContext context,
  DateTime start,
  DateTime end,
) {
  final String locale = _resolvedLocale(context);
  final String shortMonth = DateFormat('MMM', locale).format(end);
  if (start.day == end.day && start.month == end.month) {
    return '${start.day} $shortMonth';
  }
  return '${start.day}–${end.day} $shortMonth';
}
