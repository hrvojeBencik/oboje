import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import 'settings_phone_calendars_section.dart';

/// The phone calendar settings (showing the phone's calendars in Oboje,
/// and adding Oboje's events to a phone calendar with "Sync now") as a
/// sheet, for the Calendar tab's sync button.
Future<void> showPhoneCalendarsSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.calendarSyncSheetTitle,
    child: Column(
      key: const Key('phoneCalendarsSheet'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.calendarSyncSheetHint, style: context.textStyles.caption),
        const SizedBox(height: AppSpacing.space4),
        const SettingsPhoneCalendarsSection(),
      ],
    ),
  );
}
