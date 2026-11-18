import 'package:intl/intl.dart';

/// Locale-aware case helpers for text the user reads.
///
/// Dart's `toUpperCase()` / `toLowerCase()` are locale-blind. In Turkish (and
/// Azerbaijani) the dotted and dotless i pair up differently: `i` upper-cases
/// to `İ` and `ı` to `I`, and `I` lower-cases to `ı`, `İ` to `i`. Use these
/// for display (initials, section labels). Never use them for codes or
/// identifiers (invite codes, currency codes, enum names): those stay with
/// the plain methods so they are identical in every locale.
///
/// The language defaults to the one the app is showing (`Intl.defaultLocale`
/// follows the app locale, see `app.dart`).
bool _isTurkic(String? languageCode) {
  final String code = (languageCode ?? Intl.getCurrentLocale())
      .split(RegExp('[_-]'))
      .first
      .toLowerCase();
  return code == 'tr' || code == 'az';
}

/// [text] upper-cased for display in [languageCode] (default: app language).
String upperCase(String text, {String? languageCode}) {
  if (!_isTurkic(languageCode)) return text.toUpperCase();
  return text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
}

/// [text] lower-cased for display in [languageCode] (default: app language).
String lowerCase(String text, {String? languageCode}) {
  if (!_isTurkic(languageCode)) return text.toLowerCase();
  return text.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
}

/// [text] reduced for case-insensitive search, whatever the language: `I`,
/// `İ`, `ı` and `i` all become `i`. Folding is language-independent on
/// purpose, so a query typed on a Turkish keyboard finds English text and
/// the other way round.
String foldCase(String text) => text
    .replaceAll('İ', 'i')
    .replaceAll('ı', 'i')
    .toLowerCase()
    // `İ`.toLowerCase() may leave a combining dot above behind.
    .replaceAll('̇', '');
