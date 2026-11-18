import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/util/locale_case.dart';

/// The standalone month name for [month] in the app's locale ("November",
/// "studeni"), first letter upper-cased.
String spendingMonthName(BuildContext context, DateTime month) {
  final String locale = Localizations.localeOf(context).toString();
  final String name = DateFormat('LLLL', locale).format(month);
  if (name.isEmpty) return name;
  return upperCase(name[0]) + name.substring(1);
}

/// The month name for running text ("less than October", "moins qu'en
/// octobre"): the locale's own form, so French, Spanish, Italian,
/// Portuguese, Croatian and Turkish keep it lower-case while English and
/// German keep their capital.
String spendingMonthInSentence(BuildContext context, DateTime month) {
  final Locale locale = Localizations.localeOf(context);
  final String name = DateFormat('LLLL', locale.toString()).format(month);
  if (locale.languageCode == 'en' || locale.languageCode == 'de') return name;
  return lowerCase(name, languageCode: locale.languageCode);
}

/// The month title of the switcher: the month name, plus the year when it
/// is not [today]'s year.
String spendingMonthTitle(
  BuildContext context,
  DateTime month,
  DateTime today,
) {
  final String name = spendingMonthName(context, month);
  return month.year == today.year ? name : '$name ${month.year}';
}

/// The colour of the category at [rank] (0 is the largest): the accent,
/// fading with rank. One hue, so semantic colours stay free for meaning.
Color spendingRankColor(AppColorTokens c, int rank) {
  const List<double> alphas = <double>[1, 0.78, 0.6, 0.46, 0.34, 0.24];
  return c.accent.withValues(alpha: alphas[rank.clamp(0, alphas.length - 1)]);
}
