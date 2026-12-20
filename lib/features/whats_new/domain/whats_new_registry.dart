import 'package:flutter/material.dart' show Icons;

import '../../../core/l10n/app_localizations.dart';
import 'entities/whats_new_release.dart';
import 'semver.dart';

/// In-code registry of every release's "What's new" notes, newest first.
///
/// To add notes for the next release, prepend a new [WhatsNewRelease] to
/// [releases] and add its l10n keys to all 8 ARB files.
abstract final class WhatsNewRegistry {
  static final List<WhatsNewRelease> releases =
      List<WhatsNewRelease>.unmodifiable(<WhatsNewRelease>[
        WhatsNewRelease(
          version: '1.1.0',
          year: 2026,
          month: 12,
          entries: <WhatsNewEntry>[
            WhatsNewEntry(
              icon: Icons.sync_alt_rounded,
              tone: WhatsNewTone.partner,
              title: (AppLocalizations l10n) =>
                  l10n.whatsNew110CalendarSyncTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110CalendarSyncBody,
            ),
            WhatsNewEntry(
              icon: Icons.insights_outlined,
              tone: WhatsNewTone.accent,
              title: (AppLocalizations l10n) => l10n.whatsNew110MoneyToolsTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110MoneyToolsBody,
            ),
            WhatsNewEntry(
              icon: Icons.inventory_2_outlined,
              tone: WhatsNewTone.positive,
              title: (AppLocalizations l10n) =>
                  l10n.whatsNew110ReceiptArchiveTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110ReceiptArchiveBody,
            ),
            WhatsNewEntry(
              icon: Icons.account_balance_wallet_outlined,
              tone: WhatsNewTone.accent,
              title: (AppLocalizations l10n) => l10n.whatsNew110BudgetTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110BudgetBody,
            ),
            WhatsNewEntry(
              icon: Icons.receipt_long_outlined,
              tone: WhatsNewTone.positive,
              title: (AppLocalizations l10n) => l10n.whatsNew110ReceiptTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110ReceiptBody,
            ),
            WhatsNewEntry(
              icon: Icons.document_scanner_outlined,
              tone: WhatsNewTone.accent,
              title: (AppLocalizations l10n) => l10n.whatsNew110ScanListTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110ScanListBody,
            ),
            WhatsNewEntry(
              icon: Icons.widgets_outlined,
              tone: WhatsNewTone.partner,
              title: (AppLocalizations l10n) =>
                  l10n.whatsNew110CalendarWidgetsTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110CalendarWidgetsBody,
            ),
            WhatsNewEntry(
              icon: Icons.calendar_view_week_outlined,
              tone: WhatsNewTone.accent,
              title: (AppLocalizations l10n) =>
                  l10n.whatsNew110WeeklyCheckInTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110WeeklyCheckInBody,
            ),
            WhatsNewEntry(
              icon: Icons.favorite_outline_rounded,
              tone: WhatsNewTone.partner,
              title: (AppLocalizations l10n) => l10n.whatsNew110MomentsTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110MomentsBody,
            ),
            WhatsNewEntry(
              icon: Icons.event_available_outlined,
              tone: WhatsNewTone.positive,
              title: (AppLocalizations l10n) =>
                  l10n.whatsNew110CalendarFixesTitle,
              description: (AppLocalizations l10n) =>
                  l10n.whatsNew110CalendarFixesBody,
            ),
          ],
        ),
      ]);

  /// The release whose version matches [version] and has at least one entry,
  /// or `null` if [version] has no notes.
  static WhatsNewRelease? forVersion(
    String version, {
    List<WhatsNewRelease>? from,
  }) {
    final String normalized = normalizeVersion(version);
    for (final WhatsNewRelease release in from ?? releases) {
      if (normalizeVersion(release.version) == normalized &&
          release.entries.isNotEmpty) {
        return release;
      }
    }
    return null;
  }
}
