import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/first_weekday.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../../../shared/widgets/app_week_strip.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/device_events.dart';
import '../../domain/event_occurrences.dart';
import '../bloc/calendar_cubit.dart';
import '../bloc/calendar_state.dart';

/// The calendar's header (visible month, "Today", Week / Month toggle) and
/// the [AppWeekStrip] under it, wired to [CalendarCubit].
class CalendarStripSection extends StatefulWidget {
  const CalendarStripSection({
    super.key,
    required this.state,
    required this.cubit,
  });

  final CalendarLoaded state;
  final CalendarCubit cubit;

  @override
  State<CalendarStripSection> createState() => _CalendarStripSectionState();
}

class _CalendarStripSectionState extends State<CalendarStripSection> {
  /// A day inside the page on show; `null` until the user swipes, when the
  /// selected day names the month.
  DateTime? _visibleDay;

  @override
  void didUpdateWidget(CalendarStripSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.selectedDay != oldWidget.state.selectedDay) {
      _visibleDay = null;
    }
  }

  /// Dots: one per person with something that day, in `me`, `partner`,
  /// `former partner` order.
  Map<DateTime, AppWeekStripDay> _dayInfo(DateTime first, DateTime last) {
    final AppColorTokens c = context.colors;
    final CurrentPartnership current = getIt<CurrentPartnership>();
    final Map<DateTime, List<EventOccurrence>> byDay = occurrencesByDay(
      widget.state.events,
      first,
      last,
    );
    final Map<DateTime, List<DeviceEvent>> deviceByDay = deviceEventsByDay(
      widget.state.deviceEvents,
      first,
      last,
    );
    return <DateTime, AppWeekStripDay>{
      for (final DateTime day in <DateTime>{...byDay.keys, ...deviceByDay.keys})
        day: AppWeekStripDay(
          eventCount:
              (byDay[day]?.length ?? 0) + (deviceByDay[day]?.length ?? 0),
          dots: <Color>[
            for (final AuthorKind kind in AuthorKind.values)
              if ((byDay[day] ?? const <EventOccurrence>[]).any(
                (EventOccurrence o) =>
                    current.authorKind(o.event.createdBy) == kind,
              ))
                switch (kind) {
                  AuthorKind.me => c.me,
                  AuthorKind.partner => c.partner,
                  AuthorKind.former => c.textMuted,
                },
            // Phone events: one muted dot, last.
            if (deviceByDay[day]?.isNotEmpty ?? false) c.textMuted,
          ],
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final CalendarLoaded state = widget.state;
    final DateTime shown = _visibleDay ?? state.selectedDay;
    final bool otherYear = shown.year != state.today.year;
    final String title = DateFormat(
      otherYear ? 'LLLL yyyy' : 'LLLL',
      locale,
    ).format(shown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                key: const Key('calendarMonthTitle'),
                style: context.textStyles.heading,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              key: const Key('calendarTodayButton'),
              onPressed: widget.cubit.goToToday,
              child: Text(
                l10n.calendarToday,
                style: context.textStyles.label.copyWith(
                  color: context.colors.accentText,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            SizedBox(
              width: 150,
              child: AppSegmentedControl(
                segments: [l10n.calendarWeek, l10n.calendarMonth],
                selectedIndex: state.monthView ? 1 : 0,
                onChanged: (int i) => widget.cubit.setMonthView(i == 1),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        AppWeekStrip(
          selectedDay: state.selectedDay,
          today: state.today,
          monthView: state.monthView,
          firstWeekday: firstWeekdayOfDevice(context),
          dayInfo: _dayInfo,
          onDaySelected: widget.cubit.selectDay,
          onVisibleDayChanged: (DateTime day) {
            setState(() => _visibleDay = day);
            widget.cubit.showDeviceEventsAround(day);
          },
        ),
        const SizedBox(height: AppSpacing.space3),
      ],
    );
  }
}
