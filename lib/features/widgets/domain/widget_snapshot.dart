import 'dart:convert';

import 'package:intl/intl.dart' show DateFormat;

import '../../../core/l10n/app_localizations.dart';
import '../../../core/util/calendar_days.dart';

/// How many unchecked items the shopping widget lists before "+N more".
const int widgetMaxItems = 5;

/// How many upcoming events the snapshot carries. The large Upcoming widget
/// shows up to 6, and a couple of spare ones keep both calendar widgets right
/// across midnight rollovers without the app running.
const int widgetMaxEvents = 8;

/// How many days ahead each event carries a ready countdown text for
/// (`days`), so the widgets roll over at midnight on their own.
const int widgetCountdownDays = 7;

/// An upcoming occurrence the calendar widgets can name. [id] is the event's
/// id (the `oboje://calendar?event=<id>` tap target). [personal] marks a
/// "Just me" personal event without leaking any user id or name.
typedef WidgetEventInput = ({
  String id,
  String title,
  DateTime startsAt,
  DateTime? endsAt,
  bool allDay,
  String? location,
  bool personal,
});

/// The list the shopping widget shows. [openItems] are the unchecked
/// items' texts in list order.
typedef WidgetListInput = ({String id, String name, List<String> openItems});

/// Everything the home-screen widgets show, as the app knows it.
class WidgetInput {
  const WidgetInput({
    required this.paired,
    required this.now,
    this.events = const <WidgetEventInput>[],
    this.list,
    this.locked = false,
    this.solo = false,
  });

  /// Whether there is an active partnership. When false, every other
  /// field is ignored and the widgets show "Not paired yet".
  final bool paired;
  final DateTime now;

  /// The next occurrences of the shared events, soonest first.
  final List<WidgetEventInput> events;
  final WidgetListInput? list;

  /// The partnership does not have Oboje Plus: widgets show a calm
  /// "Unlock with Oboje Plus" instead of data.
  final bool locked;

  /// The user is on their own (no partner yet): the empty date widget
  /// hints at adding a date instead of planning something together.
  final bool solo;
}

/// The privacy-minimal snapshot the native widgets read (one JSON string
/// under [storageKey] in the shared App Group / SharedPreferences).
///
/// It carries only ready-to-show, already localized text: event titles with
/// their date, time and countdown, list item texts. No names, emails or
/// user ids. The only ids are the event and list ids, needed for the
/// `oboje://calendar?event=<id>` and `oboje://shopping?list=<id>` tap
/// targets.
abstract final class WidgetSnapshot {
  static const String storageKey = 'oboje_widget_snapshot';
  static const int version = 1;

  /// Builds the JSON-ready map for [input], localized with [l10n].
  static Map<String, Object?> build(WidgetInput input, AppLocalizations l10n) {
    final Map<String, Object?> strings = <String, Object?>{
      'notPaired': l10n.widgetNotPaired,
      'noLists': l10n.widgetNoLists,
      'listDone': l10n.widgetListDone,
      'noUpcoming': l10n.widgetNoUpcoming,
      'noUpcomingHint': input.solo
          ? l10n.widgetNoUpcomingHintSolo
          : l10n.widgetNoUpcomingHint,
      'addExpense': l10n.addExpense,
      'upcomingTitle': l10n.homeUpcoming,
      'nothingPlanned': l10n.widgetNothingPlanned,
      'addDateHint': l10n.widgetAddDateHint,
      'today': l10n.widgetWhenToday,
      'tomorrow': l10n.widgetWhenTomorrow,
      'justMe': l10n.eventAudienceJustMe,
      'locale': l10n.localeName,
      'inDaysOne': _inDaysTemplate(l10n, 1),
      'inDaysFew': _inDaysTemplate(l10n, 2),
      'inDaysOther': _inDaysTemplate(l10n, 5),
    };
    if (input.paired && input.locked) {
      // The native widgets already render `strings.notPaired` as their one
      // calm line when there is no data, so the locked state reuses that
      // slot for the unlock message; `locked` is there for newer widgets.
      return <String, Object?>{
        'v': version,
        'paired': false,
        'locked': true,
        'events': const <Object?>[],
        'list': null,
        'strings': <String, Object?>{
          ...strings,
          'notPaired': l10n.widgetLocked,
        },
      };
    }
    if (!input.paired) {
      return <String, Object?>{
        'v': version,
        'paired': false,
        'events': const <Object?>[],
        'list': null,
        'strings': strings,
      };
    }
    return <String, Object?>{
      'v': version,
      'paired': true,
      'events': <Object?>[
        for (final WidgetEventInput e in input.events.take(widgetMaxEvents))
          _event(e, input.now, l10n),
      ],
      'list': _list(input.list, l10n),
      'strings': strings,
    };
  }

  /// [build] encoded as the JSON string that is stored.
  static String encode(WidgetInput input, AppLocalizations l10n) =>
      jsonEncode(build(input, l10n));

  static Map<String, Object?> _event(
    WidgetEventInput event,
    DateTime now,
    AppLocalizations l10n,
  ) {
    final DateTime start = event.startsAt.toLocal();
    final DateTime eventDay = DateTime(start.year, start.month, start.day);
    DateTime lastDay = eventDay;
    if (event.endsAt != null) {
      final DateTime endLocal = event.endsAt!.toLocal();
      final DateTime endDate =
          (!event.allDay &&
              endLocal.isAfter(start) &&
              endLocal.hour == 0 &&
              endLocal.minute == 0 &&
              endLocal.second == 0 &&
              endLocal.millisecond == 0 &&
              endLocal.microsecond == 0)
          ? DateTime(endLocal.year, endLocal.month, endLocal.day - 1)
          : DateTime(endLocal.year, endLocal.month, endLocal.day);
      if (endDate.isAfter(eventDay)) lastDay = endDate;
    }
    // The countdown as seen on each coming day (today first), up to the
    // event's last covered day. The widgets show the entry for the current
    // date and move on to the next event once the day has passed, without
    // the app running. `when` is the fallback beyond the listed days.
    final List<Map<String, Object?>> days = <Map<String, Object?>>[];
    for (int i = 0; i < widgetCountdownDays; i++) {
      final DateTime day = DateTime(now.year, now.month, now.day + i);
      if (day.isAfter(lastDay)) break;
      days.add(<String, Object?>{
        'day': _isoDay(day),
        'when': _countdown(eventDay, day, l10n),
      });
    }
    return <String, Object?>{
      'id': event.id,
      'title': event.title,
      'location': event.location,
      'allDay': event.allDay,
      'personal': event.personal,
      'day': _isoDay(eventDay),
      if (lastDay.isAfter(eventDay)) 'endDay': _isoDay(lastDay),
      'date': DateFormat('EEE, d MMM', l10n.localeName).format(start),
      'time': event.allDay
          ? l10n.allDay
          : DateFormat('HH:mm', l10n.localeName).format(start),
      'when': _countdown(eventDay, now, l10n),
      'days': days,
    };
  }

  static String _isoDay(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _inDaysTemplate(AppLocalizations l10n, int sample) =>
      l10n.widgetWhenInDays(sample).replaceFirst('$sample', '{n}');

  /// "Today", "Tomorrow" or "In N days" for [eventDay] as seen on [now]'s
  /// calendar day.
  static String _countdown(
    DateTime eventDay,
    DateTime now,
    AppLocalizations l10n,
  ) {
    final int days = calendarDaysBetween(now, eventDay);
    if (days <= 0) return l10n.widgetWhenToday;
    if (days == 1) return l10n.widgetWhenTomorrow;
    return l10n.widgetWhenInDays(days);
  }

  static Map<String, Object?>? _list(
    WidgetListInput? list,
    AppLocalizations l10n,
  ) {
    if (list == null) return null;
    final List<String> shown = list.openItems.take(widgetMaxItems).toList();
    final int hidden = list.openItems.length - shown.length;
    return <String, Object?>{
      'id': list.id,
      'name': list.name,
      'items': shown,
      // All open items, so a smaller widget showing fewer rows can count
      // the rest itself.
      'total': list.openItems.length,
      'more': hidden > 0 ? l10n.widgetMore(hidden) : null,
    };
  }
}
