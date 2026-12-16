import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../settings/presentation/widgets/phone_calendars_sheet.dart';
import '../../data/phone_sync/phone_calendar_sync_service.dart';
import '../../domain/phone_sync/phone_export_status.dart';

/// The Calendar tab's sync button: opens the phone calendar settings as a
/// sheet (connect a calendar, choose where Oboje's events go, "Sync now").
/// While the sync is on it also asks for the phone's changes (at most a
/// minute apart), and it spins while a run is going.
class CalendarSyncButton extends StatelessWidget {
  const CalendarSyncButton({super.key});

  @override
  Widget build(BuildContext context) {
    final PhoneCalendarSyncService sync = getIt<PhoneCalendarSyncService>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<PhoneExportStatus>(
      valueListenable: sync.status,
      builder: (BuildContext context, PhoneExportStatus status, _) {
        final bool on = status.enabled && status.plusActive;
        return IconButton(
          key: const Key('calendarSyncButton'),
          tooltip: l10n.calendarSyncTooltip,
          onPressed: () {
            AppHaptics.tap();
            if (on && status.paused == null) sync.requestPull();
            unawaited(showPhoneCalendarsSheet(context));
          },
          icon: on && status.running
              ? SizedBox.square(
                  dimension: AppSizing.iconSmall,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colors.accentText,
                  ),
                )
              : Icon(on ? Icons.sync : Icons.sync_disabled),
        );
      },
    );
  }
}
