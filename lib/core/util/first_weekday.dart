import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/material.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:intl/intl.dart' show DateFormat;

/// The first day of the week for the user's region, as a [DateTime.weekday]
/// (`DateTime.monday` is 1 ... `DateTime.sunday` is 7).
///
/// The app ships English strings only, so the resolved app locale is plain
/// `en` and says nothing about the region (Sunday). The week start follows
/// the device locale instead (`hr_HR` and `en_GB` start on Monday, `en_US`
/// on Sunday), read from intl's date symbols, which `main` loads with
/// `initializeDateFormatting()`. Without them (tests) it falls back to the
/// app locale's `MaterialLocalizations`.
int firstWeekdayOfDevice(BuildContext context) {
  final Locale device = PlatformDispatcher.instance.locale;
  for (final String name in <String>[device.toString(), device.languageCode]) {
    if (name.isNotEmpty && DateFormat.localeExists(name)) {
      try {
        // intl counts from Monday = 0 to Sunday = 6.
        return DateFormat(null, name).dateSymbols.FIRSTDAYOFWEEK % 7 + 1;
      } on Object {
        // Symbols for this locale were not loaded; try the next name.
      }
    }
  }
  final int index = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return index == 0 ? DateTime.sunday : index;
}
