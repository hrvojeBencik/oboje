import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../push/domain/notification_prefs.dart';
import '../../../push/presentation/bloc/notification_prefs_cubit.dart';
import 'settings_budget_alerts_row.dart';
import 'settings_checkin_row.dart';
import 'settings_group.dart';

/// The NOTIFICATIONS group: a master switch, one switch per kind of
/// partner activity (list changes, expenses, calendar, thank-yous) and quiet
/// hours (default 22:00 to 07:00). Stored server-side
/// (`notification_prefs`), so the server skips what the user turned off. The
/// weekly check-in reminder is a local notification and lives on the device.
class SettingsNotificationsSection extends StatefulWidget {
  const SettingsNotificationsSection({super.key});

  @override
  State<SettingsNotificationsSection> createState() =>
      _SettingsNotificationsSectionState();
}

class _SettingsNotificationsSectionState
    extends State<SettingsNotificationsSection> {
  late final NotificationPrefsCubit _cubit = getIt<NotificationPrefsCubit>()
    ..load();

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _pickTime(int initial, ValueChanged<int> onPicked) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked != null) onPicked(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<NotificationPrefsCubit, NotificationPrefsState>(
      bloc: _cubit,
      builder: (BuildContext context, NotificationPrefsState state) {
        final NotificationPrefs prefs = state.prefs;
        final bool on = prefs.enabled && !state.systemDenied;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SettingsGroup(
              caption: l10n.settingsNotificationsSection,
              rows: [
                _SwitchRow(
                  rowKey: const Key('notifEnabledRow'),
                  label: l10n.notifEnabled,
                  value: on,
                  onChanged: state.loaded ? _cubit.setEnabled : null,
                ),
                const SettingsCheckinRow(),
                const SettingsBudgetAlertsRow(),
                if (on) ...[
                  _SwitchRow(
                    rowKey: const Key('notifListsRow'),
                    label: l10n.notifLists,
                    value: prefs.lists,
                    onChanged: _cubit.setLists,
                  ),
                  _SwitchRow(
                    rowKey: const Key('notifExpensesRow'),
                    label: l10n.notifExpenses,
                    value: prefs.expenses,
                    onChanged: _cubit.setExpenses,
                  ),
                  _SwitchRow(
                    rowKey: const Key('notifCalendarRow'),
                    label: l10n.notifCalendar,
                    value: prefs.calendar,
                    onChanged: _cubit.setCalendar,
                  ),
                  _SwitchRow(
                    rowKey: const Key('notifThanksRow'),
                    label: l10n.notifThanks,
                    value: prefs.thanks,
                    onChanged: _cubit.setThanks,
                  ),
                  _TimeRow(
                    rowKey: const Key('notifQuietFromRow'),
                    label: '${l10n.notifQuietHours}: ${l10n.notifQuietFrom}',
                    minutes: prefs.quietStartMinutes,
                    onTap: () => _pickTime(
                      prefs.quietStartMinutes,
                      _cubit.setQuietStart,
                    ),
                  ),
                  _TimeRow(
                    rowKey: const Key('notifQuietToRow'),
                    label: '${l10n.notifQuietHours}: ${l10n.notifQuietTo}',
                    minutes: prefs.quietEndMinutes,
                    onTap: () =>
                        _pickTime(prefs.quietEndMinutes, _cubit.setQuietEnd),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              state.systemDenied ? l10n.notifSystemOff : l10n.notifQuietHint,
              key: const Key('notifHint'),
              style: context.textStyles.caption,
            ),
          ],
        );
      },
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.rowKey,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Key rowKey;
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SettingsRow(
      key: rowKey,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textStyles.label)),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.rowKey,
    required this.label,
    required this.minutes,
    required this.onTap,
  });

  final Key rowKey;
  final String label;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SettingsRow(
      key: rowKey,
      onTap: onTap,
      showChevron: true,
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textStyles.label)),
          Text(
            NotificationPrefs.formatTime(minutes),
            style: context.textStyles.body,
          ),
          const SizedBox(width: AppSpacing.space2),
        ],
      ),
    );
  }
}
