import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/util/locale_case.dart';

/// Formats a release's [year] and [month] as a standalone localized label
/// (e.g. `"December 2026"`, `"Prosinac 2026"`), falling back to `'en'` when
/// date symbols for the locale have not been initialized (plain widget tests).
String formatReleaseMonthYear(BuildContext context, int year, int month) {
  final String locale = Localizations.localeOf(context).toString();
  final String resolved = DateFormat.localeExists(locale) ? locale : 'en';
  final String raw = DateFormat(
    'LLLL yyyy',
    resolved,
  ).format(DateTime(year, month));
  if (raw.isEmpty) return raw;
  return upperCase(raw[0], languageCode: resolved) + raw.substring(1);
}
