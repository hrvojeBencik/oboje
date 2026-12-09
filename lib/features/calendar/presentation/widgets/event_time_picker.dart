import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Theme;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/db/date_only.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../bloc/add_event_cubit.dart';
import '../bloc/add_event_state.dart';
import '../event_when_summary.dart';
import 'event_picker_parts.dart';
import 'event_pickers.dart';

/// Time: start and end in one compact sheet. An "All day" switch; for a
/// timed event the duration quick picks and an iOS-style wheel that edits
/// the start or the end (a segment chooses which); for an all-day event
/// the "Last day" row for multi-day spans. Everything applies live; the
/// sheet closes by dragging, the scrim or back.
Future<void> showEventTimePicker(BuildContext context, AddEventCubit cubit) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.eventChipTime,
    child: BlocProvider<AddEventCubit>.value(
      value: cubit,
      child: const _TimeSheetBody(),
    ),
  );
}

class _TimeSheetBody extends StatefulWidget {
  const _TimeSheetBody();

  @override
  State<_TimeSheetBody> createState() => _TimeSheetBodyState();
}

class _TimeSheetBodyState extends State<_TimeSheetBody> {
  bool _editEnd = false;

  /// Bumped when the value changes from outside the wheel (quick pick,
  /// segment, all-day), so the wheel re-initialises; never while it is
  /// being dragged.
  int _revision = 0;

  void _external(VoidCallback change) {
    change();
    setState(() => _revision++);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddEventCubit cubit = context.read<AddEventCubit>();
    return BlocBuilder<AddEventCubit, AddEventState>(
      builder: (BuildContext context, AddEventState state) {
        if (state is! AddEventEditing) return const SizedBox.shrink();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EventSwitchRow(
              switchKey: const Key('all-day-toggle'),
              label: l10n.allDay,
              value: state.allDay,
              onChanged: (bool v) => _external(() => cubit.toggleAllDay(v)),
            ),
            if (state.allDay)
              _lastDayRow(context, l10n, cubit, state)
            else ...[
              const SizedBox(height: AppSpacing.space2),
              _durationChips(l10n, cubit, state),
              const SizedBox(height: AppSpacing.space3),
              _segments(l10n, cubit, state),
              _wheel(context, cubit, state),
            ],
          ],
        );
      },
    );
  }

  Widget _lastDayRow(
    BuildContext context,
    AppLocalizations l10n,
    AddEventCubit cubit,
    AddEventEditing state,
  ) {
    final DateTime start = dateOnly(state.startsAt);
    final DateTime last = state.endsAt == null
        ? start
        : dateOnly(state.endsAt!);
    return EventValueRow(
      key: const Key('last-day'),
      label: l10n.eventLastDay,
      value: eventDayLabel(l10n, last, cubit.now),
      onTap: () => pickEventLastDay(
        context,
        now: cubit.now,
        initial: last,
        first: start,
        onPicked: cubit.selectEndDate,
      ),
    );
  }

  Widget _durationChips(
    AppLocalizations l10n,
    AddEventCubit cubit,
    AddEventEditing state,
  ) {
    final DateTime? end = state.endsAt;
    final Duration? length = end?.difference(state.startsAt);
    final DateTime s = state.startsAt;
    final Duration evening = DateTime(s.year, s.month, s.day, 23).difference(s);
    final bool eveningFits = s.hour < 22;

    Widget chip(String key, String label, bool selected, VoidCallback apply) =>
        AppChip(
          key: Key(key),
          label: label,
          selected: selected,
          onTap: () => _external(apply),
        );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          chip(
            'duration-30',
            l10n.durationHalfHour,
            length == const Duration(minutes: 30),
            () => cubit.selectDuration(const Duration(minutes: 30)),
          ),
          chip(
            'duration-60',
            l10n.durationOneHour,
            length == const Duration(hours: 1),
            () => cubit.selectDuration(const Duration(hours: 1)),
          ),
          chip(
            'duration-120',
            l10n.durationTwoHours,
            length == const Duration(hours: 2),
            () => cubit.selectDuration(const Duration(hours: 2)),
          ),
          chip(
            'duration-evening',
            l10n.durationEvening,
            eveningFits && length == evening,
            cubit.selectEndOfEvening,
          ),
          chip('duration-none', l10n.durationNoEnd, end == null, () {
            _editEnd = false;
            cubit.clearEnd();
          }),
        ],
      ),
    );
  }

  Widget _segments(
    AppLocalizations l10n,
    AddEventCubit cubit,
    AddEventEditing state,
  ) {
    final DateFormat hm = DateFormat('HH:mm');
    final DateTime? end = state.endsAt;
    return AppSegmentedControl(
      segments: [
        '${l10n.eventStarts} ${hm.format(state.startsAt)}',
        end == null
            ? l10n.durationNoEnd
            : '${l10n.eventEnds} ${hm.format(end)}',
      ],
      selectedIndex: _editEnd && end != null ? 1 : 0,
      onChanged: (int i) => _external(() {
        if (i == 1 && end == null) {
          cubit.selectDuration(const Duration(hours: 1));
        }
        _editEnd = i == 1;
      }),
    );
  }

  Widget _wheel(
    BuildContext context,
    AddEventCubit cubit,
    AddEventEditing state,
  ) {
    final DateTime? end = state.endsAt;
    final bool editEnd = _editEnd && end != null;
    final DateTime value = editEnd ? end : state.startsAt;
    final AppColorTokens c = context.colors;
    return SizedBox(
      height: 180,
      child: CupertinoTheme(
        data: CupertinoThemeData(
          brightness: Theme.of(context).brightness,
          textTheme: CupertinoTextThemeData(
            dateTimePickerTextStyle: context.textStyles.title.copyWith(
              color: c.text,
              fontSize: 20,
            ),
          ),
        ),
        child: CupertinoDatePicker(
          key: Key('time-wheel-${editEnd ? 'end' : 'start'}-$_revision'),
          mode: CupertinoDatePickerMode.time,
          use24hFormat: true,
          initialDateTime: value,
          onDateTimeChanged: (DateTime t) => editEnd
              ? cubit.selectEndTime(t.hour, t.minute)
              : cubit.selectTime(t.hour, t.minute),
        ),
      ),
    );
  }
}
