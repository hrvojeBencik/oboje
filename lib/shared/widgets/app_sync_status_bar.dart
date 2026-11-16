import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_status.dart';
import '../../core/theme/theme.dart';

/// Sync state pill: nothing when idle (and online), "Offline" (muted) when
/// idle but offline, "Waiting to sync" (surfaceAlt) when pending,
/// danger-styled sync error text when error. [offline] loses to a
/// non-idle [status]: a real pending/error outcome from the sync engine
/// is more specific than the generic offline notice, so it takes over.
class AppSyncStatusBar extends StatelessWidget {
  const AppSyncStatusBar({
    super.key,
    required this.status,
    this.offline = false,
  });

  final SyncStatus status;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final bool showOffline = offline && status == SyncStatus.idle;
    if (status == SyncStatus.idle && !showOffline) {
      return const SizedBox.shrink();
    }

    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isError = status == SyncStatus.error;
    final Color foreground = isError
        ? context.colors.negative
        : (showOffline ? context.colors.textMuted : context.colors.text);
    final IconData icon = isError
        ? Icons.error_outline
        : (showOffline ? Icons.cloud_off_outlined : Icons.schedule);
    final String text = isError
        ? l10n.syncError
        : (showOffline ? l10n.offlineBar : l10n.syncWaiting);

    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space2,
      ),
      decoration: BoxDecoration(
        color: isError
            ? context.colors.negativeSoft
            : context.colors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: AppSizing.iconSmall, color: foreground),
          const SizedBox(width: AppSpacing.space2),
          Expanded(
            child: Text(
              text,
              style: context.textStyles.label.copyWith(color: foreground),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
