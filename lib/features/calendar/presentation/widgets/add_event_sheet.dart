import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../domain/entities/event.dart';
import '../../domain/reminder_option.dart';
import '../bloc/add_event_cubit.dart';
import '../bloc/add_event_state.dart';
import '../event_when_summary.dart';
import '../repeat_rule_label.dart';
import 'event_pickers.dart';
import 'event_time_picker.dart';

/// Opens the add/edit event sheet. Resolves once it is dismissed, with the
/// saved `Event` if Save succeeded, or `null` otherwise (closed, or the
/// event was deleted from the edit sheet).
///
/// [initialDay] is the day a new event starts on (the calendar's selected
/// day); it defaults to today.
///
/// Like the expense sheet it is a full-height modal that can be swiped
/// down; when something was entered it asks before discarding it.
Future<Event?> showAddEventSheet(
  BuildContext context, {
  Event? editing,
  DateTime? initialDay,
}) {
  final AddEventCubit cubit = getIt<AddEventCubit>(
    param1: editing,
    param2: initialDay,
  );
  return showAppModalSheet<Event>(
    context,
    useSafeArea: true,
    confirmDismiss: (BuildContext sheetContext) async {
      if (!cubit.isDirty) return true;
      final AppLocalizations l10n = AppLocalizations.of(sheetContext);
      return showAppConfirmDialog(
        sheetContext,
        title: l10n.discardEventTitle,
        body: l10n.discardEntryBody,
        cancelLabel: l10n.keepEditingAction,
        confirmLabel: l10n.discardAction,
      );
    },
    builder: (BuildContext sheetContext) => BlocProvider<AddEventCubit>.value(
      value: cubit,
      child: const AddEventSheet(),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// The event entry screen, top to bottom: a header (close, delete when
/// editing), the big title, the one-line "when" summary, the Together /
/// Just me control, the chip row
/// (Date, Time, Repeat, Reminder, More) and the fixed save button. Pops
/// itself with the saved event once `AddEventCubit` emits `saved`.
class AddEventSheet extends StatefulWidget {
  const AddEventSheet({super.key});

  @override
  State<AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends State<AddEventSheet> {
  late final TextEditingController _title = TextEditingController(
    text: context.read<AddEventCubit>().editing?.title ?? '',
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(AddEventCubit cubit) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Event event = cubit.editing!;
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteEvent,
      body: event.repeatRule == RepeatRule.never
          ? l10n.deleteEventConfirm(event.title)
          : l10n.deleteRepeatingEventConfirm(event.title),
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.deleteEvent,
    );
    if (!confirmed || !mounted) return;
    final bool deleted = await cubit.delete();
    if (!mounted) return;
    if (deleted) {
      AppHaptics.success();
      Navigator.of(context).pop();
    } else {
      AppHaptics.error();
      _showError();
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).genericError)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.infinity,
      child: BlocConsumer<AddEventCubit, AddEventState>(
        listener: (BuildContext context, AddEventState state) {
          switch (state) {
            case AddEventSaved(:final event):
              AppHaptics.success();
              Navigator.of(context).pop(event);
            case AddEventFailure():
              AppHaptics.error();
              _showError();
            case AddEventEditing():
              break;
          }
        },
        builder: (BuildContext context, AddEventState state) {
          if (state is! AddEventEditing) {
            return const Center(child: CircularProgressIndicator());
          }
          return _body(context, state);
        },
      ),
    );
  }

  Widget _body(BuildContext context, AddEventEditing state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddEventCubit cubit = context.read<AddEventCubit>();
    final DateTime now = DateTime.now();
    final bool canSave =
        state.title.trim().isNotEmpty &&
        !state.submitting &&
        !state.endInvalid &&
        !state.untilInvalid;
    final String summary = eventWhenSummary(l10n, state, now);
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Column(
      children: [
        _Header(
          editing: cubit.isEditing,
          busy: state.submitting,
          onDelete: () => unawaited(_confirmDelete(cubit)),
        ),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.space2,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const Key('event-title-field'),
                        controller: _title,
                        autofocus: !cubit.isEditing,
                        onChanged: cubit.titleChanged,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        style: context.textStyles.heading,
                        cursorColor: context.colors.accent,
                        decoration: InputDecoration(
                          hintText: l10n.eventWhatsHappening,
                          hintStyle: context.textStyles.heading.copyWith(
                            color: context.colors.textMuted,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.space3,
                          ),
                        ),
                      ),
                      _WhenLine(
                        summary: summary,
                        onTap: () =>
                            unawaited(showEventDatePicker(context, cubit, now)),
                      ),
                    ],
                  ),
                ),
                // Nobody to share with, or hide from, while on their own:
                // events are saved shared.
                if (!context.isSolo)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space6,
                    ),
                    child: _AudienceControl(state: state, cubit: cubit),
                  ),
                _ChipRow(state: state, cubit: cubit, now: now),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.space6,
            AppSpacing.space2,
            AppSpacing.space6,
            keyboard || safeBottom <= AppSpacing.space4
                ? AppSpacing.space4
                : safeBottom,
          ),
          child: AppButton(
            key: const Key('event-save-button'),
            label: cubit.isEditing ? l10n.saveChanges : l10n.addEvent,
            onPressed: canSave ? cubit.submit : null,
            loading: state.submitting,
            haptic: false,
          ),
        ),
      ],
    );
  }
}

/// The one-line, tappable "when" summary under the title.
class _WhenLine extends StatelessWidget {
  const _WhenLine({required this.summary, required this.onTap});

  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.eventWhenSemantics(summary),
      child: ExcludeSemantics(
        child: AppPressable(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          builder: (BuildContext context, AppPressState state) => Container(
            key: const Key('event-when-line'),
            constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
            alignment: Alignment.centerLeft,
            child: Text(
              summary,
              style: context.textStyles.bodyLg.copyWith(
                color: context.colors.accentText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Together / Just me": whether the partner can change the event (a
/// personal one stays visible to them, marked as yours).
class _AudienceControl extends StatelessWidget {
  const _AudienceControl({required this.state, required this.cubit});

  final AddEventEditing state;
  final AddEventCubit cubit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return KeyedSubtree(
      key: const Key('event-audience-control'),
      child: AppSegmentedControl(
        segments: [l10n.eventAudienceTogether, l10n.eventAudienceJustMe],
        selectedIndex: state.isPersonal ? 1 : 0,
        onChanged: (int index) => cubit.selectPersonal(index == 1),
      ),
    );
  }
}

/// The scrollable chips under the summary; each shows its value (or a
/// muted label) and opens a small picker.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.state, required this.cubit, required this.now});

  final AddEventEditing state;
  final AddEventCubit cubit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String date = eventDayLabel(l10n, state.startsAt, now);
    final String time = eventTimeLabel(l10n, state, now);
    final String repeat = state.repeatRule == RepeatRule.never
        ? l10n.repeat
        : repeatRuleLabel(l10n, state.repeatRule);
    final String reminder = state.reminder.minutes == null
        ? l10n.reminder
        : l10n.reminderChipValue(reminderOptionLabel(l10n, state.reminder));
    final String location = state.location.trim();
    final String more = location.isNotEmpty
        ? location
        : state.isPinned
        ? l10n.eventPinned
        : l10n.eventChipMore;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          AppChip(
            key: const Key('dateChip'),
            icon: const Icon(Icons.calendar_today_outlined),
            label: date,
            semanticLabel: '${l10n.eventChipDate}: $date',
            onTap: () => unawaited(showEventDatePicker(context, cubit, now)),
          ),
          AppChip(
            key: const Key('timeChip'),
            icon: const Icon(Icons.schedule),
            label: time,
            semanticLabel: '${l10n.eventChipTime}: $time',
            onTap: () => unawaited(showEventTimePicker(context, cubit)),
          ),
          AppChip(
            key: const Key('repeatChip'),
            icon: const Icon(Icons.repeat),
            label: repeat,
            selected: state.repeatRule != RepeatRule.never,
            semanticLabel: '${l10n.repeat}: $repeat',
            onTap: () => unawaited(showEventRepeatPicker(context, cubit)),
          ),
          AppChip(
            key: const Key('reminderChip'),
            icon: const Icon(Icons.notifications_none),
            label: reminder,
            selected: state.reminder.minutes != null,
            semanticLabel: '${l10n.reminder}: $reminder',
            onTap: () => unawaited(showEventReminderPicker(context, cubit)),
          ),
          AppChip(
            key: const Key('moreChip'),
            icon: const Icon(Icons.more_horiz),
            label: more,
            selected: location.isNotEmpty || state.isPinned,
            semanticLabel: '${l10n.eventChipMore}: $more',
            onTap: () => unawaited(showEventMorePicker(context, cubit)),
          ),
        ],
      ),
    );
  }
}

/// Close on the left, delete on the right in edit mode.
class _Header extends StatelessWidget {
  const _Header({
    required this.editing,
    required this.busy,
    required this.onDelete,
  });

  final bool editing;
  final bool busy;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space2,
        AppSpacing.space3,
        AppSpacing.space2,
        AppSpacing.space2,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('closeEventButton'),
            tooltip: l10n.closeLabel,
            constraints: const BoxConstraints.tightFor(
              width: AppSizing.tapTarget,
              height: AppSizing.tapTarget,
            ),
            icon: Icon(Icons.close, color: c.text),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          if (editing)
            IconButton(
              key: const Key('deleteEventButton'),
              tooltip: l10n.deleteEvent,
              constraints: const BoxConstraints.tightFor(
                width: AppSizing.tapTarget,
                height: AppSizing.tapTarget,
              ),
              icon: Icon(Icons.delete_outline, color: c.negative),
              onPressed: busy ? null : onDelete,
            ),
        ],
      ),
    );
  }
}
