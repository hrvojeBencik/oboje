import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../core/util/relative_time.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../calendar/presentation/bloc/phone_export_cubit.dart';
import '../settings_group.dart';

/// "Calendar: Oboje · 14 events" over "synced 2 min ago", with "Sync now".
/// Tapping the row chooses another calendar (the events move there).
class PhoneExportStatusRow extends StatelessWidget {
  const PhoneExportStatusRow({
    super.key,
    required this.state,
    required this.now,
    required this.onChange,
    required this.onSyncNow,
  });

  final PhoneExportViewState state;
  final DateTime now;
  final VoidCallback? onChange;
  final VoidCallback? onSyncNow;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      hint: l10n.phoneExportChangeHint,
      child: SettingsRow(
        key: const Key('phoneExportStatusRow'),
        onTap: onChange,
        child: Row(
          children: [
            Expanded(
              child: _StatusText(state: state, now: now),
            ),
            const SizedBox(width: AppSpacing.space3),
            AppButton(
              key: const Key('phoneExportSyncNow'),
              label: l10n.phoneExportSyncNow,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              expand: false,
              onPressed: onSyncNow,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText({required this.state, required this.now});

  final PhoneExportViewState state;
  final DateTime now;

  String? _synced(AppLocalizations l10n) {
    if (state.status.running) return l10n.phoneExportSyncing;
    final DateTime? at = state.status.lastSyncAt;
    if (at == null) return null;
    return l10n.phoneExportSynced(relativeTime(l10n, at, now));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? synced = _synced(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.phoneExportStatus(state.calendarName ?? '…', state.count),
          style: context.textStyles.label,
        ),
        AnimatedSwitcher(
          duration: AppMotion.resolve(context, AppMotion.durationBase),
          child: Text(
            synced ?? '',
            key: ValueKey<String?>(synced),
            style: context.textStyles.caption,
          ),
        ),
      ],
    );
  }
}
