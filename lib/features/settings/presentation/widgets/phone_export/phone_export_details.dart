import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/haptics/app_haptics.dart';
import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../calendar/domain/phone_sync/phone_sync_models.dart';
import '../../../../calendar/presentation/bloc/phone_export_cubit.dart';
import 'phone_export_flow.dart';
import 'phone_export_not_in_google_notice.dart';
import 'phone_export_paused_notice.dart';
import 'phone_export_status_row.dart';

/// While the export is on: a paused notice or "waiting for Plus" when that
/// applies, a word when Google Calendar cannot see the chosen calendar,
/// and the status row with "Sync now".
class PhoneExportDetails extends StatelessWidget {
  const PhoneExportDetails({
    super.key,
    required this.state,
    required this.cubit,
    required this.run,
  });

  final PhoneExportViewState state;
  final PhoneExportCubit cubit;

  /// Runs one user action at a time.
  final Future<void> Function(Future<void> Function() job) run;

  @override
  Widget build(BuildContext context) {
    final PhoneSyncPauseReason? paused = state.status.paused;
    final bool waiting = !state.status.plusActive;
    final Divider divider = Divider(height: 1, color: context.colors.line);
    // Without Plus nothing runs, paused or not: "waiting for Plus" first.
    return Column(
      children: [
        if (waiting) ...[
          divider,
          Padding(
            key: const Key('phoneExportWaitingForPlus'),
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Text(
              AppLocalizations.of(context).phoneExportPlusLapsed,
              style: context.textStyles.caption,
            ),
          ),
        ] else if (paused != null) ...[
          divider,
          PhoneExportPausedNotice(
            reason: paused,
            onAction: () =>
                unawaited(run(() => resumePhoneExport(context, cubit, paused))),
          ),
        ],
        if (state.notInGoogle && !waiting && paused == null) ...[
          divider,
          PhoneExportNotInGoogleNotice(
            calendarName: state.calendarName ?? '',
            onMove: () => unawaited(
              run(
                () => choosePhoneExportCalendar(
                  context,
                  cubit,
                  current: state.status.calendarId,
                  preferGoogle: true,
                ),
              ),
            ),
          ),
        ],
        divider,
        PhoneExportStatusRow(
          state: state,
          now: DateTime.now(),
          onChange: () => unawaited(
            run(
              () => choosePhoneExportCalendar(
                context,
                cubit,
                current: state.status.calendarId,
              ),
            ),
          ),
          onSyncNow: paused != null || waiting || state.status.running
              ? null
              : () {
                  AppHaptics.tap();
                  unawaited(cubit.syncNow());
                },
        ),
      ],
    );
  }
}
