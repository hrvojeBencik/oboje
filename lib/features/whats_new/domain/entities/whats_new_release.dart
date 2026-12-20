import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/material.dart' show IconData;

import '../../../../core/l10n/app_localizations.dart';

/// Semantic tint for the circular icon badge of a [WhatsNewEntry].
enum WhatsNewTone {
  /// Cobalt accent (`accentSoft` / `accentText`).
  accent,

  /// Warm partner orange (`partnerSoft` / `partner`).
  partner,

  /// Positive mint (`positiveSoft` / `positive`).
  positive,
}

/// One highlight inside a [WhatsNewRelease]: an icon in a tinted circle,
/// a short title, and one warm line of copy resolved through [AppLocalizations].
@immutable
class WhatsNewEntry {
  const WhatsNewEntry({
    required this.icon,
    required this.tone,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final WhatsNewTone tone;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) description;
}

/// The release notes for one app version (e.g. `1.1.0`), together with the
/// calendar month and year it shipped.
@immutable
class WhatsNewRelease {
  const WhatsNewRelease({
    required this.version,
    required this.year,
    required this.month,
    required this.entries,
  });

  final String version;
  final int year;
  final int month;
  final List<WhatsNewEntry> entries;
}
