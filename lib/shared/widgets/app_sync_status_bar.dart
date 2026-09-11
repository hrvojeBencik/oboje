import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_status.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// Sync state pill: nothing when idle, "Waiting to sync" (surfaceAlt) when
/// pending, danger-styled sync error text when error.
class AppSyncStatusBar extends StatelessWidget {
  const AppSyncStatusBar({super.key, required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == SyncStatus.idle) return const SizedBox.shrink();

    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isError = status == SyncStatus.error;
    final Color foreground = isError ? AppColors.danger : AppColors.textPrimary;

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
          Icon(
            isError ? Icons.error_outline : Icons.schedule,
            size: AppSizes.iconSm,
            color: foreground,
          ),
          const SizedBox(width: AppSizes.s8),
          Expanded(
            child: Text(
              isError ? l10n.syncError : l10n.syncWaiting,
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
