import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:injectable/injectable.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/prefs/checkin_prefs_store.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/util/clock.dart';
import '../domain/checkin_notification.dart';
import '../domain/checkin_week.dart';

/// Keeps the weekly check-in's local notification ("Your week together is
/// ready", Sundays 19:00) scheduled: the next [checkinNotificationCount]
/// Sundays, re-planned on app start, on every resume (`LifecycleSync` hook),
/// when the partner joins or leaves (wording), and when the switch in
/// Settings changes. Does nothing without a partnership, and cancels
/// everything while the switch is off. A Sunday whose week is already
/// finished is skipped.
///
/// Permission is never asked at launch: it is requested when the user turns
/// the switch on, or finishes their first check-in.
@lazySingleton
class WeeklyCheckinScheduler {
  WeeklyCheckinScheduler(
    this._gateway,
    this._prefs,
    this._clock,
    this._current,
    this._locale,
  );

  final NotificationGateway _gateway;
  final CheckinPrefsStore _prefs;
  final Clock _clock;
  final CurrentPartnership _current;
  final LocaleCubit _locale;

  bool _started = false;

  final ValueNotifier<int> _doneChanges = ValueNotifier<int>(0);

  /// Notifies whenever a week was marked done, so the Home card can hide
  /// itself when the check-in is finished from somewhere else (a
  /// notification tap).
  ValueListenable<int> get doneChanges => _doneChanges;

  /// Plans the notifications and keeps them current while the partnership
  /// changes. Idempotent.
  void start() {
    if (_started) return;
    _started = true;
    _current.partnershipIdListenable.addListener(_onSessionChanged);
    _current.partnerIdListenable.addListener(_onSessionChanged);
    unawaited(reschedule());
  }

  void stop() {
    if (!_started) return;
    _started = false;
    _current.partnershipIdListenable.removeListener(_onSessionChanged);
    _current.partnerIdListenable.removeListener(_onSessionChanged);
  }

  void _onSessionChanged() => unawaited(reschedule());

  Future<void>? _queue;

  /// Cancels and re-plans the upcoming notifications. Idempotent; calls run
  /// one after the other so overlapping triggers never interleave.
  Future<void> reschedule() {
    final Future<void>? previous = _queue;
    final Future<void> next = previous == null
        ? _reschedule()
        : previous.then((_) => _reschedule());
    final Future<void> tail = next.catchError((Object _) {});
    _queue = tail;
    unawaited(
      tail.whenComplete(() {
        if (identical(_queue, tail)) _queue = null;
      }),
    );
    return next;
  }

  Future<void> _reschedule() async {
    await _cancelOwn();
    if (!_current.isActive || !await _prefs.notificationEnabled()) return;
    final String? done = await _prefs.doneWeekKey();
    final AppLocalizations l10n = _l10n();
    final bool solo = _current.isSolo;
    final List<DateTime> times = upcomingCheckinTimes(
      _clock.now(),
      count: checkinNotificationCount,
    );
    for (int i = 0; i < times.length; i++) {
      if (CheckinWeek.reviewing(times[i]).key == done) continue;
      await _gateway.schedule(
        id: checkinNotificationIdBase + i,
        title: solo
            ? l10n.checkinNotificationTitleSolo
            : l10n.checkinNotificationTitle,
        body: l10n.checkinNotificationBody,
        at: times[i],
        payload: checkinNotificationPayload,
      );
    }
  }

  /// Turns the Sunday reminder on or off (the Settings switch).
  Future<void> setEnabled(bool enabled) async {
    await _prefs.setNotificationEnabled(enabled);
    if (enabled) await _gateway.requestPermission();
    await reschedule();
    Analytics.track(
      AnalyticsEvent.checkinReminderToggled,
      props: <String, Object?>{'on': enabled},
    );
  }

  /// The user finished (or swiped away) the week: remember it and drop this
  /// Sunday's reminder. With [askPermission] (a finished check-in) it also
  /// asks for the notification permission, now that there is something to
  /// look forward to.
  Future<void> weekDone(String weekKey, {bool askPermission = false}) async {
    await _prefs.markWeekDone(weekKey);
    _doneChanges.value++;
    if (askPermission && await _prefs.notificationEnabled()) {
      await _gateway.requestPermission();
    }
    await reschedule();
  }

  Future<void> _cancelOwn() async {
    for (int i = 0; i < checkinNotificationCount; i++) {
      await _gateway.cancel(checkinNotificationIdBase + i);
    }
  }

  /// The app's language, read from the setting and the phone rather than
  /// `Intl.defaultLocale`: the first pass runs before the first frame, when
  /// that is still English.
  AppLocalizations _l10n() =>
      lookupAppLocalizations(currentAppLocale(_locale.state));
}
