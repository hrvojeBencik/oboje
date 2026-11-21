import 'dart:convert';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/util/first_name.dart';
import '../../../core/util/money.dart';

/// How many unchecked items the shopping widget lists before "+N more".
const int widgetMaxItems = 5;

/// How many days ahead the snapshot carries a ready countdown text for
/// (`next.days`), so the widgets roll over at midnight on their own.
const int widgetCountdownDays = 7;

/// The upcoming event the balance widget names.
typedef WidgetEventInput = ({String title, DateTime startsAt, bool allDay});

/// The list the shopping widget shows. [openItems] are the unchecked
/// items' texts in list order.
typedef WidgetListInput = ({String id, String name, List<String> openItems});

/// Everything the home-screen widgets show, as the app knows it.
class WidgetInput {
  const WidgetInput({
    required this.paired,
    required this.now,
    this.partnerName,
    this.balance = 0,
    this.currency = 'EUR',
    this.nextEvent,
    this.list,
    this.locked = false,
  });

  /// Whether there is an active partnership. When false, every other
  /// field is ignored and the widgets show "Not paired yet".
  final bool paired;
  final DateTime now;
  final String? partnerName;

  /// Running balance in minor units from the signed-in user's view:
  /// positive means the partner owes them.
  final int balance;
  final String currency;
  final WidgetEventInput? nextEvent;
  final WidgetListInput? list;

  /// The partnership does not have Oboje Plus: widgets show a calm
  /// "Unlock with Oboje Plus" instead of data.
  final bool locked;
}

/// The privacy-minimal snapshot the native widgets read (one JSON string
/// under [storageKey] in the shared App Group / SharedPreferences).
///
/// It carries only ready-to-show, already localized text: first names, a
/// formatted balance, an event title with its countdown, list item texts.
/// No emails, user ids or full names. The only id is the list id, needed
/// for the `oboje://shopping?list=<id>` tap target.
abstract final class WidgetSnapshot {
  static const String storageKey = 'oboje_widget_snapshot';
  static const int version = 1;

  /// Builds the JSON-ready map for [input], localized with [l10n].
  static Map<String, Object?> build(WidgetInput input, AppLocalizations l10n) {
    final Map<String, Object?> strings = <String, Object?>{
      'notPaired': l10n.widgetNotPaired,
      'noLists': l10n.widgetNoLists,
      'nothingPlanned': l10n.widgetNothingPlanned,
      'listDone': l10n.widgetListDone,
    };
    if (input.paired && input.locked) {
      // The native widgets already render `strings.notPaired` as their one
      // calm line when there is no data, so the locked state reuses that
      // slot for the unlock message; `locked` is there for newer widgets.
      return <String, Object?>{
        'v': version,
        'paired': false,
        'locked': true,
        'balance': null,
        'next': null,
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
        'balance': null,
        'next': null,
        'list': null,
        'strings': strings,
      };
    }
    return <String, Object?>{
      'v': version,
      'paired': true,
      'balance': _balance(input, l10n),
      'next': _next(input, l10n),
      'list': _list(input.list, l10n),
      'strings': strings,
    };
  }

  /// [build] encoded as the JSON string that is stored.
  static String encode(WidgetInput input, AppLocalizations l10n) =>
      jsonEncode(build(input, l10n));

  static Map<String, Object?> _balance(
    WidgetInput input,
    AppLocalizations l10n,
  ) {
    final String name = (input.partnerName ?? '').trim().isEmpty
        ? l10n.formerPartner
        : firstName(input.partnerName);
    if (input.balance == 0) {
      return <String, Object?>{'state': 'square', 'text': l10n.widgetAllSquare};
    }
    final String amount = formatMoney(
      input.balance.abs(),
      currency: input.currency,
    );
    return input.balance > 0
        ? <String, Object?>{
            'state': 'owed',
            'text': l10n.widgetBalanceOwesYou(name, amount),
          }
        : <String, Object?>{
            'state': 'owe',
            'text': l10n.widgetBalanceYouOwe(name, amount),
          };
  }

  static Map<String, Object?>? _next(WidgetInput input, AppLocalizations l10n) {
    final WidgetEventInput? event = input.nextEvent;
    if (event == null) return null;
    final String when = _countdown(event, input.now, l10n);
    // The same sentence as seen on each coming day (today first), up to the
    // event's own day. The widgets show the entry for the current date and
    // drop the event once its day has passed, without the app running.
    final DateTime start = event.startsAt.toLocal();
    final DateTime eventDay = DateTime(start.year, start.month, start.day);
    final List<Map<String, Object?>> days = <Map<String, Object?>>[];
    for (int i = 0; i < widgetCountdownDays; i++) {
      final DateTime day = DateTime(
        input.now.year,
        input.now.month,
        input.now.day + i,
      );
      if (day.isAfter(eventDay)) break;
      final String dayWhen = i == 0 ? when : _countdown(event, day, l10n);
      days.add(<String, Object?>{
        'day': _isoDay(day),
        'text': l10n.widgetNextEvent(event.title, dayWhen),
      });
    }
    return <String, Object?>{
      'title': event.title,
      'when': when,
      'text': l10n.widgetNextEvent(event.title, when),
      'days': days,
    };
  }

  static String _isoDay(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _countdown(
    WidgetEventInput event,
    DateTime now,
    AppLocalizations l10n,
  ) {
    final DateTime start = event.startsAt.toLocal();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime day = DateTime(start.year, start.month, start.day);
    // Calendar days, not 24h blocks, so DST changes do not shift the count.
    final int days = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    if (days <= 0) {
      return !event.allDay && start.isBefore(now)
          ? l10n.widgetNextNow
          : l10n.widgetNextToday;
    }
    if (days == 1) return l10n.widgetNextTomorrow;
    return l10n.widgetNextInDays(days);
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
