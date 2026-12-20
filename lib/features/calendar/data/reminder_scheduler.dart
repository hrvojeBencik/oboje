import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show Locale;
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import '../../../core/db/converters.dart' show RepeatRule;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_ids.dart';
import '../../../core/util/clock.dart';
import '../domain/entities/event.dart';
import '../domain/event_occurrences.dart';
import '../domain/reminder_option.dart';
import '../domain/repositories/events_repository.dart';

/// How far into the future a reminder may still be scheduled. Notifications
/// further out than this are simply skipped this round — [start]'s
/// subscription re-applies every time `EventsRepository.watchAll`
/// emits, so an event drifting inside the horizon (or its `reminderMinutes`
/// changing) gets scheduled on the next emission, and [LifecycleSync]'s
/// resume hook ([reschedule]) re-applies the same rolling window whenever
/// the app comes back to the foreground.
const Duration _horizon = Duration(days: 30);

/// Hard cap on reminders scheduled at once, across every event. iOS keeps
/// only the 64 soonest pending local notifications per app, so this stays
/// well under it. When more are due inside [_horizon] (e.g. a daily
/// repeating event), the soonest [_maxScheduled] win; the window keeps
/// rolling because every pass re-plans from "now".
const int _maxScheduled = 40;

/// Debounce between an `EventsRepository.watchAll` emission and
/// actually re-scheduling — same shape as `SyncEngine`'s outbox debounce
/// (`core/sync/sync_engine.dart`), so a burst of edits (e.g. typing a new
/// title) settles into one cancel-and-reschedule pass instead of one per
/// keystroke.
const Duration _debounce = Duration(milliseconds: 300);

/// Keeps local reminder notifications in sync with events that have a
/// `reminderMinutes` set (spec §4.1 `events`): subscribes to
/// `EventsRepository.watchAll()`, and on every emission (debounced)
/// cancels every pending notification and reschedules one per event whose
/// reminder time is still in the future and within [_horizon] — an
/// idempotent cancel-all-and-reschedule pass, so it never has to reconcile
/// against what's already scheduled.
///
/// Permission is requested lazily, the first time there is something to
/// schedule (never at app launch) — see [NotificationGateway.requestPermission].
/// If denied, [permissionDenied] becomes `true` and every later pass skips
/// scheduling (still calling `cancelAll` first) without asking again.
///
/// `SessionCubit` calls [start] right alongside `SyncEngine.start` and
/// [stop] alongside `SyncEngine.stop`; `LifecycleSync` calls [reschedule]
/// on every resume.
@lazySingleton
class ReminderScheduler {
  ReminderScheduler(
    this._events,
    this._gateway,
    this._clock, {
    @ignoreParam Duration debounce = _debounce,
  }) : _debounceDuration = debounce;

  final EventsRepository _events;
  final NotificationGateway _gateway;
  final Clock _clock;

  /// Overridable in tests (real `Timer`s otherwise cost every test 300ms)
  /// — same shape as `AttachmentUploader`'s `backoff` constructor
  /// parameter (`features/attachments/data/attachment_uploader.dart`).
  final Duration _debounceDuration;

  StreamSubscription<List<Event>>? _sub;
  Timer? _debounceTimer;
  bool _started = false;

  /// The most recent list `watchAll` emitted, re-applied by
  /// [reschedule] without waiting for a new emission.
  List<Event>? _latestEvents;

  bool _permissionRequested = false;

  /// Whether [NotificationGateway.requestPermission] was denied. Sticky
  /// for the lifetime of the app (permission is only ever asked once —
  /// see the class doc): once `true`, every later pass skips scheduling.
  bool get permissionDenied => _permissionDenied;
  bool _permissionDenied = false;

  /// Subscribes to `EventsRepository.watchUpcoming(now)`. Idempotent: a
  /// second call while already started does nothing.
  void start() {
    if (_started) return;
    _started = true;
    _sub = _events.watchAll().listen((events) {
      _latestEvents = events;
      _debounceTimer?.cancel();
      _debounceTimer = Timer(
        _debounceDuration,
        () => unawaited(_apply(events)),
      );
    });
  }

  /// Cancels the subscription, any pending debounce timer and every
  /// scheduled reminder: after a sign-out nothing of the old space may fire.
  ///
  /// Deliberately does not `await` `_sub?.cancel()`: `watchUpcoming` is
  /// backed by a drift "watch" query in `DriftEventsRepository`, and
  /// awaiting the cancellation of a drift watch-query subscription can
  /// hang forever in a widget test — see the matching comment on
  /// `SyncEngine.stop` (`core/sync/sync_engine.dart`). Nothing here
  /// depends on the cancellation having actually finished.
  Future<void> stop() async {
    unawaited(_sub?.cancel());
    _sub = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _started = false;
    _latestEvents = null;
    try {
      await _enqueue(_cancelReminders);
    } on Object catch (error) {
      // Signing out must not fail because a notification could not be
      // cancelled.
      debugPrint('ReminderScheduler: cancelling reminders failed: $error');
    }
  }

  /// The last queued job, `null` when idle.
  Future<void>? _queue;

  /// Runs [job] after the ones before it, so a pass that is still scheduling
  /// never interleaves with the cancellation in [stop].
  Future<void> _enqueue(Future<void> Function() job) {
    final Future<void>? previous = _queue;
    final Future<void> next = previous == null
        ? job()
        : previous.then((_) => job());
    final Future<void> tail = next.catchError((Object _) {});
    _queue = tail;
    unawaited(
      tail.whenComplete(() {
        if (identical(_queue, tail)) _queue = null;
      }),
    );
    return next;
  }

  /// Re-applies the last known event list immediately, without waiting for
  /// the debounce timer or a new `watchUpcoming` emission. Called by
  /// `LifecycleSync`'s resume hook so an event whose reminder time slipped
  /// into the past while the app was backgrounded is dropped promptly, and
  /// one that drifted inside [_horizon] is picked up. A no-op before
  /// [start] has produced its first emission.
  Future<void> reschedule() async {
    final List<Event>? events = _latestEvents;
    if (events == null) return;
    await _apply(events);
  }

  Future<void> _apply(List<Event> events) => _enqueue(() async {
    // Stopped while waiting in the queue: nothing may be scheduled any more.
    if (_started) await _plan(events);
  });

  Future<void> _plan(List<Event> events) async {
    final DateTime now = _clock.now().toLocal();
    final DateTime horizonEnd = now.add(_horizon);
    // Repeating events contribute one reminder per occurrence inside the
    // window, so this reads every event (a series' first start may be long
    // past) rather than only upcoming ones.
    final List<_DueReminder> all = <_DueReminder>[];
    for (final Event event in events) {
      final int? minutes = event.reminderMinutes;
      if (minutes == null) continue;
      final Duration lead = Duration(minutes: minutes);
      final bool repeats = event.repeatRule != RepeatRule.never;
      for (final EventOccurrence o in occurrencesInRange(
        event,
        now,
        horizonEnd.add(lead).add(const Duration(days: 1)),
        maxOccurrences: _maxScheduled,
      )) {
        final DateTime fireAt = reminderFireTime(
          occurrenceStart: o.start,
          allDay: event.allDay,
          reminderMinutes: minutes,
        );
        if (fireAt.isAfter(now) && !fireAt.isAfter(horizonEnd)) {
          all.add(_DueReminder(event, o.start, fireAt, repeats));
        }
      }
    }
    all.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    final List<_DueReminder> due = all.take(_maxScheduled).toList();

    if (due.isEmpty) {
      await _cancelReminders();
      return;
    }

    if (!_permissionRequested) {
      _permissionRequested = true;
      final bool granted = await _gateway.requestPermission();
      _permissionDenied = !granted;
    }

    await _cancelReminders();
    if (_permissionDenied) return;

    for (final reminder in due) {
      if (!_started) return;
      final Event event = reminder.event;
      await _gateway.schedule(
        id: _idFor(reminder),
        title: event.title,
        body: _body(event, reminder.start),
        at: reminder.fireAt,
        payload: event.id,
      );
    }
  }

  /// Cancels every pending event reminder. Unlike `cancelAll` this leaves
  /// every other feature's notifications (check-ins, warranties, budget
  /// alerts: `notification_ids.dart`) alone.
  Future<void> _cancelReminders() async {
    for (final int id in await _gateway.pendingIds()) {
      if (isEventReminderNotificationId(id)) await _gateway.cancel(id);
    }
  }

  /// Stable per-notification id: a 31-bit hash of the event id (plus the
  /// occurrence start for repeating events, so each occurrence is
  /// distinct), so re-scheduling replaces rather than duplicates, and the
  /// sign bit is never set (the plugin's `id` is a signed 32-bit int on
  /// Android).
  int _idFor(_DueReminder r) => eventReminderNotificationId(
    (r.repeats ? '${r.event.id}@${r.start.millisecondsSinceEpoch}' : r.event.id)
        .hashCode,
  );

  String _body(Event event, DateTime start) {
    // The language the app is showing (`Intl.defaultLocale` follows it, see
    // `ObojeApp`); English if that language is not translated.
    final Locale locale = Locale(
      Intl.getCurrentLocale().split(RegExp('[_-]')).first,
    );
    final AppLocalizations l10n = AppLocalizations.delegate.isSupported(locale)
        ? lookupAppLocalizations(locale)
        : lookupAppLocalizations(const Locale('en'));
    if (event.allDay) {
      final int daysBefore = (event.reminderMinutes ?? 0) ~/ 1440;
      if (daysBefore <= 0) {
        return '${l10n.today} · ${l10n.allDay}';
      }
      final String label = _reminderLabel(
        l10n,
        ReminderOptionMinutes.fromMinutes(event.reminderMinutes),
      );
      return l10n.reminderBody(label, l10n.allDay);
    }
    final String label = _reminderLabel(
      l10n,
      ReminderOptionMinutes.fromMinutes(event.reminderMinutes),
    );
    final String time = DateFormat('HH:mm').format(start.toLocal());
    return l10n.reminderBody(label, time);
  }

  /// Copied from `AddEventSheet._reminderLabel`
  /// (`presentation/widgets/add_event_sheet.dart`) — that one is private
  /// to its file — to keep this class self-contained. Mirrors
  /// `EventsDaoX.optionalValue`'s doc for the same reasoning
  /// (`data/events_dao_x.dart`).
  String _reminderLabel(AppLocalizations l10n, ReminderOption option) =>
      switch (option) {
        ReminderOption.none => l10n.reminderNone,
        ReminderOption.m15 => l10n.reminder15m,
        ReminderOption.h1 => l10n.reminder1h,
        ReminderOption.d1 => l10n.reminder1d,
        ReminderOption.w1 => l10n.reminder1w,
      };
}

class _DueReminder {
  const _DueReminder(this.event, this.start, this.fireAt, this.repeats);

  final Event event;
  final DateTime start;
  final bool repeats;
  final DateTime fireAt;
}
