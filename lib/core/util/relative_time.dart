import '../l10n/app_localizations.dart';

/// "Just now" / "5 min ago" / "2 h ago" / "yesterday" / "3 days ago" for
/// [time] relative to [now], e.g. Home's partner-active caption
/// (`HomePartnerStrip`,
/// ../../features/home/presentation/widgets/home_partner_strip.dart). A
/// negative or sub-minute difference (including [time] in the future)
/// reads as "just now" rather than a negative duration.
String relativeTime(AppLocalizations l10n, DateTime time, DateTime now) {
  final Duration diff = now.difference(time);
  if (diff.inMinutes < 1) return l10n.relativeJustNow;
  if (diff.inMinutes < 60) return l10n.relativeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.relativeHoursAgo(diff.inHours);
  if (diff.inDays == 1) return l10n.relativeYesterday;
  return l10n.relativeDaysAgo(diff.inDays);
}
