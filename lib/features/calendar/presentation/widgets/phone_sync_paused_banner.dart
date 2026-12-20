import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../data/phone_sync/phone_calendar_sync_service.dart';
import '../../domain/phone_sync/phone_export_status.dart';
import '../../domain/phone_sync/phone_sync_models.dart';
import '../phone_export_texts.dart';

/// On the Calendar tab, while the phone calendar sync has paused itself
/// (and Plus is active): why, and "Review" (Settings). Dismissible until
/// the next pause. Building it also asks the sync for the phone's changes
/// (at most a minute apart); `HomeShellScreen` asks again each time the
/// Calendar tab is opened.
class PhoneSyncPausedBanner extends StatefulWidget {
  const PhoneSyncPausedBanner({super.key});

  @override
  State<PhoneSyncPausedBanner> createState() => _PhoneSyncPausedBannerState();
}

class _PhoneSyncPausedBannerState extends State<PhoneSyncPausedBanner> {
  final PhoneCalendarSyncService _sync = getIt<PhoneCalendarSyncService>();
  PhoneSyncPauseReason? _dismissed;

  @override
  void initState() {
    super.initState();
    _sync.status.addListener(_onStatus);
    _sync.requestPull();
  }

  /// Once the pause is over, a later one shows again even for the same
  /// reason.
  void _onStatus() {
    if (_sync.status.value.paused == null) _dismissed = null;
  }

  @override
  void dispose() {
    _sync.status.removeListener(_onStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PhoneExportStatus>(
      valueListenable: _sync.status,
      builder: (BuildContext context, PhoneExportStatus status, _) {
        // Without Plus the sync waits; Settings says so, not this banner.
        final PhoneSyncPauseReason? reason = status.enabled && status.plusActive
            ? status.paused
            : null;
        final bool show = reason != null && reason != _dismissed;
        return AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.durationBase),
          curve: AppMotion.easeStandard,
          child: show
              ? _Banner(
                  reason: reason,
                  onDismiss: () => setState(() => _dismissed = reason),
                )
              : const SizedBox(width: double.infinity),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.reason, required this.onDismiss});

  final PhoneSyncPauseReason reason;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('phoneSyncPausedBanner'),
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pause_circle_outline, color: context.colors.warning),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    l10n.phoneExportBannerTitle,
                    style: context.textStyles.label,
                  ),
                ),
                IconButton(
                  key: const Key('phoneSyncPausedDismiss'),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: const Icon(Icons.close, size: AppSizing.iconSmall),
                  onPressed: onDismiss,
                ),
              ],
            ),
            Text(
              phoneExportPausedText(l10n, reason),
              style: context.textStyles.caption,
            ),
            const SizedBox(height: AppSpacing.space3),
            AppButton(
              key: const Key('phoneSyncPausedReview'),
              label: l10n.phoneExportBannerReview,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              expand: false,
              onPressed: () {
                AppHaptics.tap();
                context.router.push(const SettingsRoute());
              },
            ),
          ],
        ),
      ),
    );
  }
}
