import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_picker_row.dart';
import '../../domain/reminder_option.dart';
import '../bloc/add_event_cubit.dart';
import '../bloc/add_event_state.dart';
import '../event_when_summary.dart';
import '../repeat_rule_label.dart';
import 'event_picker_parts.dart';

// The small pickers behind the chips of the add/edit event sheet. Each is
// a bottom sheet with one decision: choosing an option applies it through
// the cubit and closes the sheet. They follow the cubit live (the sheet is
// built under its own `BlocProvider.value`), since a picker may stay open
// while its value changes.

/// Shows [builder] in a bottom sheet that reads [cubit] live.
Future<void> _showEventSheet(
  BuildContext context,
  AddEventCubit cubit, {
  required String title,
  required Widget Function(BuildContext, AddEventEditing) builder,
}) {
  return AppBottomSheet.show<void>(
    context,
    title: title,
    child: BlocProvider<AddEventCubit>.value(
      value: cubit,
      child: BlocBuilder<AddEventCubit, AddEventState>(
        builder: (BuildContext context, AddEventState state) {
          if (state is! AddEventEditing) return const SizedBox.shrink();
          return builder(context, state);
        },
      ),
    ),
  );
}

/// The Saturday of the current weekend: today on a Saturday or Sunday.
DateTime thisWeekend(DateTime now) {
  final DateTime d = dateOnly(now);
  if (d.weekday >= DateTime.saturday) return d;
  return DateTime(d.year, d.month, d.day + (DateTime.saturday - d.weekday));
}

/// The Monday after [now].
DateTime nextWeek(DateTime now) {
  final DateTime d = dateOnly(now);
  return DateTime(d.year, d.month, d.day + (8 - d.weekday));
}

/// Date: quick picks (Today, Tomorrow, This weekend, Next week) over an
/// inline calendar. Any choice applies and closes the sheet.
Future<void> showEventDatePicker(
  BuildContext context,
  AddEventCubit cubit,
  DateTime now,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return _showEventSheet(
    context,
    cubit,
    title: l10n.chipDateTitle,
    builder: (BuildContext sheetContext, AddEventEditing state) {
      final DateTime current = dateOnly(state.startsAt);
      final DateTime today = dateOnly(now);
      final List<(String, DateTime)> quick = [
        (l10n.today, today),
        (l10n.tomorrow, DateTime(today.year, today.month, today.day + 1)),
        (l10n.thisWeekend, thisWeekend(now)),
        (l10n.nextWeek, nextWeek(now)),
      ];
      void choose(DateTime date) {
        cubit.selectDate(date);
        Navigator.of(sheetContext).pop();
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpacing.space2,
              children: [
                for (final (String, DateTime) q in quick)
                  AppChip(
                    key: Key('date-quick-${q.$1}'),
                    label: q.$1,
                    selected: q.$2 == current,
                    onTap: () => choose(q.$2),
                  ),
              ],
            ),
          ),
          CalendarDatePicker(
            key: const Key('date-calendar'),
            initialDate: current,
            firstDate: DateTime(math.min(now.year - 1, current.year)),
            lastDate: DateTime(
              math.max(now.year + 5, current.year + 1),
              12,
              31,
            ),
            onDateChanged: (DateTime date) {
              AppHaptics.selection();
              choose(date);
            },
          ),
        ],
      );
    },
  );
}

/// Repeat: the rules as rows. "Never" applies and closes; any other rule
/// stays open so the optional "Until" date can be set, with a Done button.
Future<void> showEventRepeatPicker(BuildContext context, AddEventCubit cubit) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return _showEventSheet(
    context,
    cubit,
    title: l10n.repeat,
    builder: (BuildContext sheetContext, AddEventEditing state) {
      final DateTime? until = state.repeatUntil;
      final bool repeats = state.repeatRule != RepeatRule.never;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final RepeatRule rule in RepeatRule.values)
            AppPickerRow(
              key: Key('repeat-${rule.name}'),
              label: repeatRuleLabel(l10n, rule),
              selected: state.repeatRule == rule,
              onTap: () {
                cubit.selectRepeat(rule);
                if (rule == RepeatRule.never) Navigator.of(sheetContext).pop();
              },
            ),
          if (repeats) ...[
            const SizedBox(height: AppSpacing.space2),
            EventSwitchRow(
              switchKey: const Key('until-toggle'),
              label: l10n.repeatUntil,
              value: until != null,
              onChanged: cubit.toggleRepeatUntil,
            ),
            if (until != null)
              EventValueRow(
                key: const Key('until-date'),
                label: l10n.repeatUntilDate,
                value: eventDayLabel(
                  l10n,
                  until,
                  cubit.now,
                  relative: false,
                ),
                onTap: () => unawaited(
                  _pickDate(
                    sheetContext,
                    now: cubit.now,
                    initial: until,
                    first: dateOnly(state.startsAt),
                    onPicked: cubit.selectRepeatUntil,
                  ),
                ),
              ),
            if (state.untilInvalid)
              Text(
                l10n.repeatUntilError,
                key: const Key('until-error'),
                style: context.textStyles.caption.copyWith(
                  color: context.colors.negative,
                ),
              ),
            if (cubit.isEditing)
              Text(l10n.repeatSeriesNote, style: context.textStyles.caption),
            const SizedBox(height: AppSpacing.space3),
            AppButton(
              label: l10n.chipDone,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ],
      );
    },
  );
}

/// Reminder: the options as rows; choosing one applies and closes.
Future<void> showEventReminderPicker(
  BuildContext context,
  AddEventCubit cubit,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return _showEventSheet(
    context,
    cubit,
    title: l10n.reminder,
    builder: (BuildContext sheetContext, AddEventEditing state) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final ReminderOption option in ReminderOption.values)
          AppPickerRow(
            key: Key('reminder-${option.name}'),
            label: reminderOptionLabel(l10n, option),
            selected: state.reminder == option,
            onTap: () {
              cubit.selectReminder(option);
              Navigator.of(sheetContext).pop();
            },
          ),
      ],
    ),
  );
}

/// More: location and the pin-countdown switch, applied live.
Future<void> showEventMorePicker(BuildContext context, AddEventCubit cubit) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return _showEventSheet(
    context,
    cubit,
    title: l10n.eventMoreTitle,
    builder: (BuildContext sheetContext, AddEventEditing state) => _MoreBody(
      cubit: cubit,
      state: state,
      onDone: () => Navigator.of(sheetContext).pop(),
    ),
  );
}

class _MoreBody extends StatefulWidget {
  const _MoreBody({
    required this.cubit,
    required this.state,
    required this.onDone,
  });

  final AddEventCubit cubit;
  final AddEventEditing state;
  final VoidCallback onDone;

  @override
  State<_MoreBody> createState() => _MoreBodyState();
}

class _MoreBodyState extends State<_MoreBody> {
  late final TextEditingController _location = TextEditingController(
    text: widget.state.location,
  );

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space3,
      children: [
        TextField(
          key: const Key('location-field'),
          controller: _location,
          onChanged: widget.cubit.locationChanged,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => widget.onDone(),
          decoration: InputDecoration(
            hintText: l10n.locationHint,
            prefixIcon: const Icon(Icons.place_outlined),
          ),
        ),
        EventSwitchRow(
          switchKey: const Key('pin-toggle'),
          label: l10n.pinCountdown,
          value: widget.state.isPinned,
          onChanged: widget.cubit.togglePinned,
        ),
        AppButton(
          label: l10n.chipDone,
          variant: AppButtonVariant.secondary,
          onPressed: widget.onDone,
        ),
      ],
    );
  }
}

/// The localized name of a reminder [option] ("None", "15 min", ...).
String reminderOptionLabel(AppLocalizations l10n, ReminderOption option) =>
    switch (option) {
      ReminderOption.none => l10n.reminderNone,
      ReminderOption.m15 => l10n.reminder15m,
      ReminderOption.h1 => l10n.reminder1h,
      ReminderOption.d1 => l10n.reminder1d,
      ReminderOption.w1 => l10n.reminder1w,
    };

/// Opens the themed Material date dialog and reports the choice.
Future<void> _pickDate(
  BuildContext context, {
  required DateTime now,
  required DateTime initial,
  required DateTime first,
  required ValueChanged<DateTime> onPicked,
}) async {
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: initial.isBefore(first) ? first : initial,
    firstDate: first,
    lastDate: DateTime(math.max(now.year + 5, initial.year + 1), 12, 31),
  );
  if (picked != null) {
    AppHaptics.selection();
    onPicked(picked);
  }
}

/// Picks the last day of an all-day event (not before [first]).
Future<void> pickEventLastDay(
  BuildContext context, {
  required DateTime now,
  required DateTime initial,
  required DateTime first,
  required ValueChanged<DateTime> onPicked,
}) => _pickDate(
  context,
  now: now,
  initial: initial,
  first: first,
  onPicked: onPicked,
);
