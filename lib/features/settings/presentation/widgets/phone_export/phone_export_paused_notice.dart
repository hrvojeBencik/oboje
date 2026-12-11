import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../calendar/domain/phone_sync/phone_sync_models.dart';
import '../../../../calendar/presentation/phone_export_texts.dart';

/// Why the sync paused itself, calmly, and the one thing that carries on:
/// add the missing events back, choose a calendar, or allow access.
class PhoneExportPausedNotice extends StatelessWidget {
  const PhoneExportPausedNotice({
    super.key,
    required this.reason,
    required this.onAction,
  });

  final PhoneSyncPauseReason reason;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String action = switch (reason) {
      PhoneSyncPauseReason.massDelete => l10n.phoneExportResume,
      PhoneSyncPauseReason.calendarMissing => l10n.phoneExportChooseCalendar,
      PhoneSyncPauseReason.permission => l10n.phoneExportAllowAccess,
    };
    return Padding(
      key: const Key('phoneExportPaused'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.pause_circle_outline,
            size: AppSizing.iconSmall,
            color: context.colors.warning,
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phoneExportPausedText(l10n, reason),
                  style: context.textStyles.caption,
                ),
                const SizedBox(height: AppSpacing.space3),
                AppButton(
                  key: const Key('phoneExportPausedAction'),
                  label: action,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: onAction,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
