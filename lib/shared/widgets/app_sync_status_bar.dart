import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_status.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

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
        ? AppColors.danger
        : (showOffline ? AppColors.textMuted : AppColors.textPrimary);
    final IconData icon = isError
        ? Icons.error_outline
        : (showOffline ? Icons.cloud_off_outlined : Icons.schedule);
    final String text = isError
        ? l10n.syncError
        : (showOffline ? l10n.offlineBar : l10n.syncWaiting);

    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s12,
        vertical: AppSizes.s8,
      ),
      decoration: BoxDecoration(
        color: isError ? AppColors.dangerSoft : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: AppSizes.iconSm, color: foreground),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.label.copyWith(color: foreground),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
