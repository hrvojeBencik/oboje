import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../calendar/domain/device_calendar_source.dart';
import '../../../calendar/presentation/bloc/device_calendar_cubit.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import 'phone_export/phone_export_block.dart';
import 'settings_group.dart';

/// The PHONE CALENDARS group: a switch (off by default) that, when turned
/// on, asks the phone for calendar access and then lists its calendars to
/// tick. If access is refused it explains calmly and offers the system
/// settings. Nothing here asks for permission until the switch is used.
/// Below, "Add Oboje events to my calendar" ([PhoneExportBlock]); the
/// calendar Oboje created for that is left out of the list.
class SettingsPhoneCalendarsSection extends StatefulWidget {
  const SettingsPhoneCalendarsSection({super.key});

  @override
  State<SettingsPhoneCalendarsSection> createState() =>
      _SettingsPhoneCalendarsSectionState();
}

class _SettingsPhoneCalendarsSectionState
    extends State<SettingsPhoneCalendarsSection> {
  final DeviceCalendarCubit _cubit = getIt<DeviceCalendarCubit>();

  @override
  void initState() {
    super.initState();
    // Reads the saved choice; never prompts.
    unawaited(_cubit.load());
  }

  Future<void> _setEnabled(bool on) async {
    // Turning the phone's calendars on is a Plus feature; turning them
    // off is always allowed.
    if (on && !await requirePlus(context, PlusFeature.phoneCalendars)) return;
    AppHaptics.selection();
    unawaited(_cubit.setEnabled(on));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<DeviceCalendarCubit, DeviceCalendarState>(
      bloc: _cubit,
      builder: (BuildContext context, DeviceCalendarState state) {
        return SettingsGroup(
          caption: l10n.settingsPhoneCalendars,
          rows: [
            SettingsRow(
              key: const Key('settingsPhoneCalendarsRow'),
              onTap: state.busy ? null : () => _setEnabled(!state.enabled),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: AppSpacing.space2,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.settingsPhoneCalendars,
                                style: context.textStyles.label,
                              ),
                            ),
                            const PlusBadge(),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l10n.settingsPhoneCalendarsHint,
                          style: context.textStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Switch(
                    key: const Key('settingsPhoneCalendarsSwitch'),
                    value: state.enabled,
                    onChanged: state.busy ? null : _setEnabled,
                  ),
                ],
              ),
            ),
            if (state.blocked)
              _DeniedRow(onOpenSettings: _cubit.openSystemSettings),
            if (state.active) ..._calendarRows(context, l10n, state),
            const PhoneExportBlock(),
          ],
        );
      },
    );
  }

  List<Widget> _calendarRows(
    BuildContext context,
    AppLocalizations l10n,
    DeviceCalendarState state,
  ) {
    if (state.visibleCalendars.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Text(
            l10n.settingsPhoneCalendarsNone,
            key: const Key('settingsPhoneCalendarsNone'),
            style: context.textStyles.caption,
          ),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space3,
          AppSpacing.space4,
          AppSpacing.space1,
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            l10n.settingsPhoneCalendarsPick,
            style: context.textStyles.caption,
          ),
        ),
      ),
      for (final DeviceCalendarInfo calendar in state.visibleCalendars)
        _CalendarRow(
          key: ValueKey<String>('phoneCalendar:${calendar.id}'),
          calendar: calendar,
          selected: state.selectedIds.contains(calendar.id),
          onToggle: () {
            AppHaptics.selection();
            unawaited(_cubit.toggleCalendar(calendar.id));
          },
        ),
    ];
  }
}

class _CalendarRow extends StatelessWidget {
  const _CalendarRow({
    super.key,
    required this.calendar,
    required this.selected,
    required this.onToggle,
  });

  final DeviceCalendarInfo calendar;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final int? color = calendar.colorValue;
    return Semantics(
      checked: selected,
      child: SettingsRow(
        onTap: onToggle,
        child: Row(
          children: [
            Container(
              key: const Key('phoneCalendarDot'),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color == null ? context.colors.textMuted : Color(color),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Text(
                calendar.name,
                style: context.textStyles.label,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ExcludeSemantics(
              child: Checkbox(value: selected, onChanged: (_) => onToggle()),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeniedRow extends StatelessWidget {
  const _DeniedRow({required this.onOpenSettings});

  final Future<void> Function() onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('settingsPhoneCalendarsDenied'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsPhoneCalendarsDenied,
            style: context.textStyles.caption,
          ),
          const SizedBox(height: AppSpacing.space3),
          AppButton(
            label: l10n.settingsPhoneCalendarsOpenSettings,
            variant: AppButtonVariant.secondary,
            expand: false,
            onPressed: () => unawaited(onOpenSettings()),
          ),
        ],
      ),
    );
  }
}
