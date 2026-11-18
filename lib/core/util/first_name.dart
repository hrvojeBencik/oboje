import 'package:flutter/widgets.dart' show StringCharacters;

import 'locale_case.dart';

/// The first whitespace-separated word of [displayName], for running text
/// ("Hrvoje logged 5.000,00 din.", "shared with Hrvoje"). A person who
/// signed up with a full name is addressed by their first name only; the
/// full name stays where it identifies them (Home header, Settings).
///
/// Returns the trimmed full string when there is no word to take, and an
/// empty string for `null` or blank input. Emoji and other multi-unit
/// characters stay whole because only whitespace splits the string.
String firstName(String? displayName) {
  final String trimmed = (displayName ?? '').trim();
  if (trimmed.isEmpty) return '';
  final List<String> words = trimmed.split(RegExp(r'\s+'));
  final String first = words.first.trim();
  return first.isEmpty ? trimmed : first;
}

/// [firstName] that keeps `null` as `null` (a name that is not known yet).
String? firstNameOrNull(String? displayName) =>
    displayName == null ? null : firstName(displayName);

/// The upper-cased first character of [name] for an avatar, `'?'` when
/// blank. Safe for emoji (takes a whole grapheme, not a UTF-16 unit).
String nameInitial(String? name) {
  final String trimmed = (name ?? '').trim();
  return trimmed.isEmpty ? '?' : upperCase(trimmed.characters.first);
}
