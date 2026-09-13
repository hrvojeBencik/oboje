import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/util/clock.dart';
import '../domain/entities/event.dart';
import '../domain/reminder_option.dart';
import '../domain/repositories/events_repository.dart';

/// How far into the future a reminder may still be scheduled. Notifications
/// further out than this are simply skipped this round — [start]'s
/// subscription re-applies every time `EventsRepository.watchUpcoming`
/// emits, so an event drifting inside the horizon (or its `reminderMinutes`
/// changing) gets scheduled on the next emission, and [LifecycleSync]'s
/// resume hook ([reschedule]) re-applies the same rolling window whenever
/// the app comes back to the foreground.
const Duration _horizon = Duration(days: 30);

/// Debounce between an `EventsRepository.watchUpcoming` emission and
/// actually re-scheduling — same shape as `SyncEngine`'s outbox debounce
/// (`core/sync/sync_engine.dart`), so a burst of edits (e.g. typing a new
/// title) settles into one cancel-and-reschedule pass instead of one per
/// keystroke.
const Duration _debounce = Duration(milliseconds: 300);

/// Keeps local reminder notifications in sync with events that have a
/// `reminderMinutes` set (spec §4.1 `events`): subscribes to
/// `EventsRepository.watchUpcoming(now)`, and on every emission (debounced)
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

  /// The most recent list `watchUpcoming` emitted, re-applied by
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
    _sub = _events.watchUpcoming(_clock.now()).listen((events) {
      _latestEvents = events;
      _debounceTimer?.cancel();
      _debounceTimer = Timer(
        _debounceDuration,
        () => unawaited(_apply(events)),
      );
    });
  }

  /// Cancels the subscription and any pending debounce timer.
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

  Future<void> _apply(List<Event> events) async {
    final DateTime now = _clock.now();
    final DateTime horizonEnd = now.add(_horizon);
    final List<_DueReminder> due = [
      for (final event in events)
        if (event.reminderMinutes != null)
          if (_fireAt(event) case final DateTime fireAt
              when fireAt.isAfter(now) && !fireAt.isAfter(horizonEnd))
            _DueReminder(event, fireAt),
    ];

    if (due.isEmpty) {
      await _gateway.cancelAll();
      return;
    }

    if (!_permissionRequested) {
      _permissionRequested = true;
      final bool granted = await _gateway.requestPermission();
      _permissionDenied = !granted;
    }

    await _gateway.cancelAll();
    if (_permissionDenied) return;

    for (final reminder in due) {
      final Event event = reminder.event;
      await _gateway.schedule(
        id: _idFor(event),
        title: event.title,
        body: _body(event),
        at: reminder.fireAt,
        payload: event.id,
      );
    }
  }

  DateTime _fireAt(Event event) =>
      event.startsAt.subtract(Duration(minutes: event.reminderMinutes!));

  /// Stable per-event notification id: a 31-bit hash of the event id, so
  /// re-scheduling the same event always replaces rather than duplicates
  /// it, and never collides with `Object.hashCode`'s sign bit turning
  /// negative (the plugin's `id` is a signed 32-bit int on Android).
  int _idFor(Event event) => event.id.hashCode & 0x7fffffff;

  String _body(Event event) {
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));
    final String label = _reminderLabel(
      l10n,
      ReminderOptionMinutes.fromMinutes(event.reminderMinutes),
    );
    final String time = DateFormat('HH:mm').format(event.startsAt.toLocal());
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
  const _DueReminder(this.event, this.fireAt);

  final Event event;
  final DateTime fireAt;
}
