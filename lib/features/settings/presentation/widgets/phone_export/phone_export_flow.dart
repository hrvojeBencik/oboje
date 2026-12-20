import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/haptics/app_haptics.dart';
import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/plus/plus_feature.dart';
import '../../../../../shared/widgets/app_snack_bar.dart';
import '../../../../calendar/domain/device_calendar_source.dart';
import '../../../../calendar/domain/phone_sync/phone_export_status.dart';
import '../../../../calendar/domain/phone_sync/phone_sync_models.dart';
import '../../../../calendar/presentation/bloc/phone_export_cubit.dart';
import '../../../../plus/presentation/plus_gate.dart';
import 'phone_export_explainer_sheet.dart';
import 'phone_export_picker_sheet.dart';

/// Turning the export on: Plus, the explainer, full calendar access, then
/// the calendar picker.
Future<void> turnOnPhoneExport(
  BuildContext context,
  PhoneExportCubit cubit,
) async {
  if (!await requirePlus(context, PlusFeature.phoneCalendars)) return;
  if (!context.mounted || !await showPhoneExportExplainer(context)) return;
  if (context.mounted) await choosePhoneExportCalendar(context, cubit);
}

/// Picks the calendar and turns the export on there (or moves it);
/// [preferGoogle] (moving out of a calendar Google cannot see) starts on
/// the Google calendar instead of the current one. A
/// calendar the phone cannot create, or one that takes no events, opens
/// the picker again with a word of explanation. Needs Plus (the paywall
/// otherwise): without it a move would only remove the copies.
Future<void> choosePhoneExportCalendar(
  BuildContext context,
  PhoneExportCubit cubit, {
  String? current,
  bool preferGoogle = false,
}) async {
  if (!await requirePlus(context, PlusFeature.phoneCalendars)) return;
  if (!context.mounted) return;
  if (!await cubit.ensureAccess()) {
    if (context.mounted) _needsAccess(context, cubit);
    return;
  }
  bool createFailed = false;
  while (context.mounted) {
    final List<DeviceCalendarInfo> calendars = await cubit.writableCalendars();
    if (!context.mounted) return;
    final PhoneExportTarget? target = await showPhoneExportPicker(
      context,
      calendars: calendars,
      current: current,
      createFailed: createFailed,
      preferGoogle: preferGoogle,
    );
    if (target == null || !context.mounted) return;
    switch (await cubit.choose(target)) {
      case PhoneExportOutcome.done:
        AppHaptics.success();
        return;
      case PhoneExportOutcome.createFailed:
        createFailed = true;
      case PhoneExportOutcome.calendarUnavailable:
        if (context.mounted) {
          _snack(context, AppLocalizations.of(context).phoneExportUnavailable);
        }
      case PhoneExportOutcome.permission:
        if (context.mounted) _needsAccess(context, cubit);
        return;
      case PhoneExportOutcome.needsPlus:
        // Plus lapsed while the picker was open.
        if (context.mounted) {
          await requirePlus(context, PlusFeature.phoneCalendars);
        }
        return;
    }
  }
}

/// Turning the export off: Oboje's events leave the phone calendar.
Future<void> turnOffPhoneExport(
  BuildContext context,
  PhoneExportCubit cubit,
) async {
  final String removed = AppLocalizations.of(context).phoneExportRemoved;
  await cubit.turnOff();
  if (context.mounted) _snack(context, removed, confirm: true);
}

/// The paused notice's action: add the missing events back, choose a
/// calendar, or ask for access again. Needs Plus (the paywall otherwise).
Future<void> resumePhoneExport(
  BuildContext context,
  PhoneExportCubit cubit,
  PhoneSyncPauseReason reason,
) async {
  if (!await requirePlus(context, PlusFeature.phoneCalendars)) return;
  if (!context.mounted) return;
  switch (reason) {
    case PhoneSyncPauseReason.massDelete:
      await cubit.resume();
    case PhoneSyncPauseReason.calendarMissing:
      await choosePhoneExportCalendar(context, cubit);
    case PhoneSyncPauseReason.permission:
      if (await cubit.ensureAccess()) {
        await cubit.resume();
      } else if (context.mounted) {
        _needsAccess(context, cubit);
      }
  }
}

void _needsAccess(BuildContext context, PhoneExportCubit cubit) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: AppSnackBarContent(message: l10n.phoneExportNeedsAccess),
      action: SnackBarAction(
        label: l10n.settingsPhoneCalendarsOpenSettings,
        onPressed: () => unawaited(cubit.openSystemSettings()),
      ),
    ),
  );
}

void _snack(BuildContext context, String message, {bool confirm = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: AppSnackBarContent(message: message, confirm: confirm),
      ),
    );
}
