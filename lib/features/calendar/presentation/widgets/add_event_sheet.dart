import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/event.dart';
import '../repeat_rule_label.dart';
import '../../domain/reminder_option.dart';
import '../bloc/add_event_cubit.dart';
import '../bloc/add_event_state.dart';

/// Opens `AddEventSheet` for creating a new event, or editing [editing]
/// when given, matching `AddEvent.dc.html`. Resolves once the sheet is
/// dismissed, with the saved `Event` if Save succeeded, or `null`
/// otherwise.
///
/// Builds its own keyboard-safe modal instead of the shared
/// `AppBottomSheet` (../../../../shared/widgets/app_bottom_sheet.dart),
/// matching `AddTransactionSheet`
/// (../../../finance/presentation/widgets/add_transaction_sheet.dart) —
/// see that file's doc comment for why `AppBottomSheet` doesn't cope with
/// a focused text field.
Future<Event?> showAddEventSheet(BuildContext context, {Event? editing}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final AddEventCubit cubit = getIt<AddEventCubit>(param1: editing);
  return showAppModalSheet<Event>(
    context,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => BlocProvider<AddEventCubit>.value(
      value: cubit,
      child: AddEventSheet(
        title: cubit.isEditing ? l10n.editEvent : l10n.newEvent,
      ),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// Sheet chrome (grabber + title) plus body: title, date/time, all-day,
/// location, reminder and pin fields. Pops itself with the saved event
/// once `AddEventCubit` emits `saved`.
class AddEventSheet extends StatelessWidget {
  const AddEventSheet({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space6,
          AppSpacing.space3,
          AppSpacing.space6,
          AppSpacing.space6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSheetGrabber(),
            const SizedBox(height: AppSpacing.space3),
            Text(title, style: context.textStyles.title),
            const SizedBox(height: AppSpacing.space3),
            const _AddEventBody(),
          ],
        ),
      ),
    );
  }
}

/// Pops the sheet with the saved event, shows an error SnackBar on
/// failure, and renders [_AddEventForm] once loaded.
class _AddEventBody extends StatelessWidget {
  const _AddEventBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<AddEventCubit, AddEventState>(
      listener: (BuildContext context, AddEventState state) {
        switch (state) {
          case AddEventSaved(:final event):
            AppHaptics.success();
            Navigator.of(context).pop(event);
          case AddEventFailure():
            AppHaptics.error();
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.genericError)));
          case AddEventEditing():
            break;
        }
      },
      builder: (BuildContext context, AddEventState state) {
        if (state is! AddEventEditing) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return _AddEventForm(state: state);
      },
    );
  }
}

class _AddEventForm extends StatefulWidget {
  const _AddEventForm({required this.state});

  final AddEventEditing state;

  @override
  State<_AddEventForm> createState() => _AddEventFormState();
}

class _AddEventFormState extends State<_AddEventForm> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.state.title,
  );
  late final TextEditingController _locationController = TextEditingController(
    text: widget.state.location,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddEventCubit cubit = context.read<AddEventCubit>();
    final AddEventEditing state = widget.state;
    final bool canSave =
        state.title.trim().isNotEmpty &&
        !state.submitting &&
        !state.endInvalid &&
        !state.untilInvalid;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
      children: [
        AppTextField(
          controller: _titleController,
          hint: l10n.eventTitleHint,
          autofocus: !cubit.isEditing,
          textCapitalization: TextCapitalization.sentences,
          onChanged: cubit.titleChanged,
        ),
        _DateTimeRow(state: state, cubit: cubit),
        _ToggleRow(
          label: l10n.allDay,
          value: state.allDay,
          onChanged: cubit.toggleAllDay,
        ),
        _EndSection(state: state, cubit: cubit),
        _RepeatSection(state: state, cubit: cubit),
        AppTextField(
          controller: _locationController,
          hint: l10n.locationHint,
          onChanged: cubit.locationChanged,
        ),
        _ReminderSection(
          selected: state.reminder,
          onSelect: cubit.selectReminder,
        ),
        _ToggleRow(
          switchKey: const Key('pin-toggle'),
          label: l10n.pinCountdown,
          value: state.isPinned,
          onChanged: cubit.togglePinned,
        ),
        AppButton(
          label: l10n.save,
          onPressed: canSave ? cubit.submit : null,
          haptic: false,
        ),
      ],
    );
  }
}

/// The date field, plus the time field when the event is not all-day.
class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({required this.state, required this.cubit});

  final AddEventEditing state;
  final AddEventCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.space3,
      children: [
        Expanded(
          child: _DateField(
            key: const Key('start-date'),
            date: state.startsAt,
            onChanged: cubit.selectDate,
          ),
        ),
        if (!state.allDay)
          Expanded(
            child: _TimeField(
              key: const Key('start-time'),
              date: state.startsAt,
              onChanged: cubit.selectTime,
            ),
          ),
      ],
    );
  }
}

/// The "Ends" switch and, when on, the end date (and time, unless
/// all-day).
class _EndSection extends StatelessWidget {
  const _EndSection({required this.state, required this.cubit});

  final AddEventEditing state;
  final AddEventCubit cubit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? end = state.endsAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space2,
      children: [
        _ToggleRow(
          switchKey: const Key('end-toggle'),
          label: l10n.eventEnds,
          value: end != null,
          onChanged: cubit.toggleEnd,
        ),
        if (end != null)
          Row(
            spacing: AppSpacing.space3,
            children: [
              Expanded(
                child: _DateField(
                  key: const Key('end-date'),
                  date: end,
                  onChanged: cubit.selectEndDate,
                ),
              ),
              if (!state.allDay)
                Expanded(
                  child: _TimeField(
                    key: const Key('end-time'),
                    date: end,
                    onChanged: cubit.selectEndTime,
                  ),
                ),
            ],
          ),
        if (state.endInvalid)
          Text(
            l10n.eventEndError,
            key: const Key('end-error'),
            style: context.textStyles.caption.copyWith(
              color: context.colors.negative,
            ),
          ),
      ],
    );
  }
}

/// The repeat chips, plus the "Until" switch and date for a repeating
/// event.
class _RepeatSection extends StatelessWidget {
  const _RepeatSection({required this.state, required this.cubit});

  final AddEventEditing state;
  final AddEventCubit cubit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? until = state.repeatUntil;
    final bool repeats = state.repeatRule != RepeatRule.never;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space2,
      children: [
        Text(
          l10n.repeat,
          style: context.textStyles.label.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            for (final RepeatRule rule in RepeatRule.values)
              AppChip(
                label: repeatRuleLabel(l10n, rule),
                selected: state.repeatRule == rule,
                onTap: () => cubit.selectRepeat(rule),
              ),
          ],
        ),
        if (repeats) ...[
          _ToggleRow(
            switchKey: const Key('until-toggle'),
            label: l10n.repeatUntil,
            value: until != null,
            onChanged: cubit.toggleRepeatUntil,
          ),
          if (until != null)
            _DateField(
              key: const Key('until-date'),
              date: until,
              onChanged: cubit.selectRepeatUntil,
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
        ],
      ],
    );
  }
}

/// The reminder label and its row of selectable chips.
class _ReminderSection extends StatelessWidget {
  const _ReminderSection({required this.selected, required this.onSelect});

  final ReminderOption selected;
  final ValueChanged<ReminderOption> onSelect;

  static String _label(AppLocalizations l10n, ReminderOption option) =>
      switch (option) {
        ReminderOption.none => l10n.reminderNone,
        ReminderOption.m15 => l10n.reminder15m,
        ReminderOption.h1 => l10n.reminder1h,
        ReminderOption.d1 => l10n.reminder1d,
        ReminderOption.w1 => l10n.reminder1w,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space2,
      children: [
        Text(
          l10n.reminder,
          style: context.textStyles.label.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            for (final ReminderOption option in ReminderOption.values)
              AppChip(
                label: _label(l10n, option),
                selected: selected == option,
                onTap: () => onSelect(option),
              ),
          ],
        ),
      ],
    );
  }
}

/// Toggle row matching `.row` + a switch, used for "All day" and "Pin
/// countdown on Home".
class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.switchKey,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key? switchKey;

  @override
  Widget build(BuildContext context) {
    // The whole row toggles, not just the small `Switch` hit target — it
    // sits inside a `SingleChildScrollView` (`AddEventSheet`), and a tap
    // that lands a few pixels off the switch's thumb/track should still
    // register instead of silently doing nothing.
    return InkWell(
      onTap: () {
        AppHaptics.selection();
        onChanged(!value);
      },
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textStyles.label)),
          Switch(
            key: switchKey,
            value: value,
            activeTrackColor: context.colors.accent,
            onChanged: (bool v) {
              AppHaptics.selection();
              onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}

/// Filled date input matching `.input.filled`; tapping opens a themed
/// `showDatePicker`.
class _DateField extends StatelessWidget {
  const _DateField({super.key, required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(math.min(now.year - 1, date.year)),
      lastDate: DateTime(math.max(now.year + 5, date.year + 1)),
    );
    if (picked != null) {
      AppHaptics.selection();
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pick(context),
      child: Container(
        height: AppSizing.buttonLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: context.colors.surface,
          border: Border.all(color: context.colors.line),
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        ),
        child: Text(
          DateFormat('EEE, d MMM').format(date),
          style: context.textStyles.body,
        ),
      ),
    );
  }
}

/// Filled time input matching `.input.filled`; tapping opens a themed
/// `showTimePicker`.
class _TimeField extends StatelessWidget {
  const _TimeField({super.key, required this.date, required this.onChanged});

  final DateTime date;
  final void Function(int hour, int minute) onChanged;

  Future<void> _pick(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(date),
    );
    if (picked != null) onChanged(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pick(context),
      child: Container(
        height: AppSizing.buttonLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: context.colors.surface,
          border: Border.all(color: context.colors.line),
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        ),
        child: Text(
          DateFormat('HH:mm').format(date),
          style: context.textStyles.body,
        ),
      ),
    );
  }
}
