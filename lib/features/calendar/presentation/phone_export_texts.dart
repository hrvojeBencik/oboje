import '../../../core/l10n/app_localizations.dart';
import '../domain/phone_sync/phone_sync_models.dart';

/// The words for a paused phone calendar sync, for Settings and the
/// Calendar tab's banner.
String phoneExportPausedText(
  AppLocalizations l10n,
  PhoneSyncPauseReason reason,
) => switch (reason) {
  PhoneSyncPauseReason.massDelete => l10n.phoneExportPausedMassDelete,
  PhoneSyncPauseReason.calendarMissing => l10n.phoneExportPausedCalendarMissing,
  PhoneSyncPauseReason.permission => l10n.phoneExportPausedPermission,
};
