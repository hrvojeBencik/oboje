import 'package:intl/intl.dart';

import '../../../core/db/converters.dart' show RepeatRule;
import '../../../core/db/date_only.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/util/calendar_days.dart';
import 'bloc/add_event_state.dart';

/// "Today", "Tomorrow" (when [relative]), or "Sat 21 Nov" (with the year when it is not the
/// current one) for [day], relative to [now].
String eventDayLabel(
  AppLocalizations l10n,
  DateTime day,
  DateTime now, {
  bool relative = true,
}) {
  final DateTime d = dateOnly(day.toLocal());
  final DateTime today = dateOnly(now.toLocal());
  final int diff = calendarDaysBetween(today, d);
  if (relative && diff == 0) return l10n.today;
  if (relative && diff == 1) return l10n.tomorrow;
  return DateFormat(d.year == today.year ? 'EEE d MMM' : 'EEE d MMM y')
      .format(d);
}

/// The repeat rule as a phrase: "Every week", "Every 2 weeks", ...; `null`
/// for [RepeatRule.never].
String? repeatPhrase(AppLocalizations l10n, RepeatRule rule) => switch (rule) {
  RepeatRule.never => null,
  RepeatRule.daily => l10n.repeatEveryDay,
  RepeatRule.weekly => l10n.repeatEveryWeek,
  RepeatRule.everyTwoWeeks => l10n.repeatEveryTwoWeeksPhrase,
  RepeatRule.monthly => l10n.repeatEveryMonth,
  RepeatRule.yearly => l10n.repeatEveryYear,
};

/// "19:00 – 20:00", "19:00", or (all-day) "All day"; an end on another day
/// than the start reads "19:00 – Sun 22 Nov 01:00".
String eventTimeLabel(
  AppLocalizations l10n,
  AddEventEditing state,
  DateTime now,
) {
  if (state.allDay) return l10n.allDay;
  final DateFormat hm = DateFormat('HH:mm');
  final DateTime startLocal = state.startsAt.toLocal();
  final String start = hm.format(startLocal);
  final DateTime? end = state.endsAt?.toLocal();
  if (end == null) return start;
  final String endLabel = isSameCalendarDay(end, startLocal)
      ? hm.format(end)
      : '${eventDayLabel(l10n, end, now)} ${hm.format(end)}';
  return l10n.eventSummaryRange(start, endLabel);
}

/// The one-line "when" summary of the event being edited, for example
/// "Tomorrow · 19:00 – 20:00", "Sat 21 Nov · All day" or
/// "Every week · from Mon 23 Nov · 19:00 – 20:00".
String eventWhenSummary(
  AppLocalizations l10n,
  AddEventEditing state,
  DateTime now,
) {
  final bool repeats = state.repeatRule != RepeatRule.never;
  final String day;
  if (state.allDay &&
      state.endsAt != null &&
      dateOnly(state.endsAt!).isAfter(dateOnly(state.startsAt))) {
    day = l10n.eventSummaryRange(
      eventDayLabel(l10n, state.startsAt, now, relative: !repeats),
      eventDayLabel(l10n, state.endsAt!, now, relative: !repeats),
    );
  } else {
    day = eventDayLabel(l10n, state.startsAt, now, relative: !repeats);
  }
  final String time = eventTimeLabel(l10n, state, now);
  final String? repeat = repeatPhrase(l10n, state.repeatRule);
  String summary;
  if (repeat == null) {
    summary = l10n.eventSummaryJoin(day, time);
  } else {
    summary = l10n.eventSummaryJoin(l10n.eventSummaryRepeat(repeat, day), time);
    final DateTime? until = state.repeatUntil;
    if (until != null) {
      summary = l10n.eventSummaryUntil(
        summary,
        eventDayLabel(l10n, until, now, relative: false),
      );
    }
  }
  return summary;
}
