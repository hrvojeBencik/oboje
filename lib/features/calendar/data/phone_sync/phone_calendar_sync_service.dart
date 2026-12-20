import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/entities/event.dart';
import '../../domain/phone_sync/phone_export_status.dart';
import '../../domain/phone_sync/phone_sync_models.dart';
import '../../domain/phone_sync/phone_sync_planner.dart';
import '../../domain/repositories/events_repository.dart';
import '../device_calendar_prefs_store.dart';
import 'phone_calendar_link_store.dart';
import 'phone_sync_executor.dart';
import 'phone_sync_reader.dart';
import 'phone_sync_reporting.dart';

/// The colour of the calendar Oboje creates (the brand cobalt, as ARGB;
/// the phone shows it next to the calendar's name).
const int obojeCalendarColor = 0xFF1F4BFF;

/// The name of the calendar Oboje creates.
const String obojeCalendarName = 'Oboje';

/// Keeps the user's phone calendar in step with Oboje ("Add Oboje events to
/// my calendar", Settings > Phone calendars, Plus).
///
/// Runs while the export is on, Plus is active and full calendar access is
/// granted. Pushes (Oboje → phone) follow the events table, debounced;
/// pulls (phone → Oboje) run on app start, on resume, after enabling, when
/// the Calendar tab opens and on "Sync now", at most every [pullInterval]
/// unless forced. Every run, enable, move, removal and undo goes through
/// one serial queue, so two never overlap and a pull never pushes its own
/// change back. The decisions are `planPhoneSync`'s; this only reads,
/// plans and carries out. Errors never escape: they are reported as
/// `phone_calendar.error`, and a lost permission or a vanished calendar
/// pauses the sync (never deletes anything).
///
/// When Plus lapses it waits and leaves the copies as they are. Signing out
/// and changing space remove the copies: `SessionCubit` calls [removeAll]
/// before it wipes the database.
@lazySingleton
class PhoneCalendarSyncService with WidgetsBindingObserver {
  PhoneCalendarSyncService(
    this._source,
    this._prefs,
    this._links,
    this._events,
    this._current,
    this._plus,
    this._clock, {
    @ignoreParam Duration debounce = const Duration(seconds: 2),
    @ignoreParam Duration pullInterval = const Duration(seconds: 60),
  }) : _debounceDuration = debounce,
       _pullEvery = pullInterval;

  final DeviceCalendarSource _source;
  final DeviceCalendarPrefsStore _prefs;
  final PhoneCalendarLinkStore _links;
  final EventsRepository _events;
  final CurrentPartnership _current;
  final PlusAccess _plus;
  final Clock _clock;
  final Duration _debounceDuration;
  final Duration _pullEvery;

  final ValueNotifier<PhoneExportStatus> _status =
      ValueNotifier<PhoneExportStatus>(const PhoneExportStatus());
  final StreamController<PhoneCalendarDeletion> _deletions =
      StreamController<PhoneCalendarDeletion>.broadcast();

  bool _started = false;
  bool _plusWasActive = false;
  String? _attachedId;
  StreamSubscription<List<Event>>? _eventsSub;
  List<Event>? _latest;
  Timer? _pushTimer;
  bool _pushQueued = false;
  DateTime? _lastPull;
  final PhoneSyncCounts _unreported = PhoneSyncCounts();
  Future<void> _tail = Future<void>.value();

  /// The export's state, for Settings and the Calendar tab.
  ValueListenable<PhoneExportStatus> get status => _status;

  /// Oboje events deleted because their copy was deleted in the phone.
  Stream<PhoneCalendarDeletion> get deletions => _deletions.stream;

  /// Re-reads [status] from the saved choice (a screen that shows it).
  Future<void> refreshStatus() => _serial(_publish);

  /// Follows the session, Plus and the app's lifecycle. Idempotent; called
  /// once from `main.dart`.
  void start() {
    if (_started) return;
    _started = true;
    _plusWasActive = _plus.canUsePhoneCalendars;
    WidgetsBinding.instance.addObserver(this);
    _current.partnershipIdListenable.addListener(_attach);
    _plus.listenable.addListener(_onPlus);
    _attach();
    unawaited(_serial(_publish));
  }

  /// Stops following everything (tests).
  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _current.partnershipIdListenable.removeListener(_attach);
    _plus.listenable.removeListener(_onPlus);
    _detach();
    await idle();
  }

  /// Completes once every queued job has run (tests).
  Future<void> idle() async {
    Future<void> seen;
    do {
      seen = _tail;
      await seen;
    } while (!identical(seen, _tail));
  }

  Future<T> _serial<T>(Future<T> Function() job) {
    final Future<T> next = _tail.then((_) => job());
    _tail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  void _attach() {
    final String? id = _current.partnershipId;
    if (id == _attachedId) return;
    _detach();
    if (id == null) return;
    _attachedId = id;
    bool first = true;
    _eventsSub = _events.watchAll().listen((List<Event> events) {
      _latest = events;
      if (first) {
        first = false;
        requestPull(force: true);
      } else {
        _schedulePush();
      }
    }, onError: (Object error) => debugPrint('PhoneCalendarSync: $error'));
  }

  void _detach() {
    unawaited(_eventsSub?.cancel());
    _eventsSub = null;
    _attachedId = null;
    _latest = null;
    _pushTimer?.cancel();
  }

  void _onPlus() {
    final bool active = _plus.canUsePhoneCalendars;
    final bool regained = active && !_plusWasActive;
    _plusWasActive = active;
    if (regained) {
      requestPull(force: true);
    } else {
      unawaited(_serial(_publish));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) requestPull();
  }

  void _schedulePush() {
    _pushTimer?.cancel();
    _pushTimer = Timer(_debounceDuration, () {
      if (_pushQueued) return;
      _pushQueued = true;
      unawaited(
        _serial(() {
          _pushQueued = false;
          return _guarded(() => _run(pull: false));
        }),
      );
    });
  }

  /// Reads the phone's changes back (and pushes Oboje's). At most every
  /// [_pullEvery] unless [force]d.
  void requestPull({bool force = false}) {
    final DateTime now = _clock.now();
    final DateTime? last = _lastPull;
    if (!force && last != null && now.difference(last) < _pullEvery) {
      return;
    }
    _lastPull = now;
    unawaited(_serial(() => _guarded(() => _run(pull: true))));
  }

  /// "Sync now": a full run right away.
  Future<void> syncNow() {
    _lastPull = _clock.now();
    return _serial(() => _guarded(() => _run(pull: true)));
  }

  Future<void> _guarded(Future<void> Function() job) async {
    try {
      await job();
    } catch (error) {
      debugPrint('PhoneCalendarSync: run failed: $error');
      PhoneSyncErrors().report('read', error);
    } finally {
      _setRunning(false);
      await _publish();
    }
  }

  void _setRunning(bool running) {
    if (_status.value.running == running) return;
    _status.value = _status.value.copyWith(running: running);
  }

  Future<void> _publish() async {
    final DeviceCalendarPrefs p = await _prefs.read();
    final String? partnershipId = _current.partnershipId;
    // From the links, not the last run: after a cold start while paused or
    // without Plus no run has counted them yet.
    final int count = p.exportEnabled && partnershipId != null
        ? await _links.count(partnershipId)
        : 0;
    _status.value = PhoneExportStatus(
      enabled: p.exportEnabled,
      calendarId: p.exportCalendarId,
      createdByApp: p.exportCalendarCreatedByApp,
      paused: PhoneSyncPauseReason.fromName(p.exportPausedReason),
      lastSyncAt: p.exportLastSyncAt,
      running: _status.value.running,
      plusActive: _plus.canUsePhoneCalendars,
      count: count,
    );
  }

  Future<void> _pause(PhoneSyncPauseReason reason) async {
    final DeviceCalendarPrefs before = await _prefs.read();
    if (before.exportPausedReason == reason.name) return;
    await _prefs.update(
      (DeviceCalendarPrefs p) => p.copyWith(exportPausedReason: reason.name),
    );
    Analytics.track(
      AnalyticsEvent.phoneCalendarPaused,
      props: <String, Object?>{'reason': reason.analyticsName},
    );
  }

  /// One run. [restore] (after a pause) adds missing copies again instead
  /// of deleting; [scanTarget] (on enabling) adopts copies already in the
  /// target calendar, so a reinstall never duplicates.
  Future<void> _run({
    required bool pull,
    bool restore = false,
    bool scanTarget = false,
  }) async {
    final DeviceCalendarPrefs prefs = await _prefs.read();
    final String? target = prefs.exportCalendarId;
    if (!prefs.exportEnabled || target == null) return;
    if (prefs.exportPausedReason != null && !restore) return;
    final String? partnershipId = _current.partnershipId;
    final List<Event>? events = _latest;
    if (partnershipId == null || events == null) return;
    if (partnershipId != _attachedId) return;
    if (!_plus.canUsePhoneCalendars) return;
    _setRunning(true);
    if (await _source.access() != DeviceCalendarAccess.granted) {
      return _pause(PhoneSyncPauseReason.permission);
    }
    final List<DeviceCalendarInfo> calendars = await _source.calendars();
    final bool exists = calendars.any((DeviceCalendarInfo c) => c.id == target);
    final List<PhoneLink> links = await _links.all();
    final DateTime now = _clock.now();
    final String? me = _current.userId;
    final PhoneSyncErrors errors = PhoneSyncErrors();
    final PhoneSyncExecutor executor = PhoneSyncExecutor(
      source: _source,
      links: _links,
      events: _events,
      calendarId: target,
      partnershipId: partnershipId,
      now: now,
      me: me,
      errors: errors,
      onDeleted: _deletions.add,
    );
    try {
      final PhoneSyncReads reads = exists && (pull || scanTarget)
          ? await readPhone(
              source: _source,
              links: links,
              events: events,
              partnershipId: partnershipId,
              me: me,
              now: now,
              target: target,
              calendars: calendars,
              pull: pull,
              scanTarget: scanTarget,
              errors: errors,
            )
          : const PhoneSyncReads();
      final PhoneSyncPlan plan = planPhoneSync(
        PhoneSyncInput(
          now: now,
          me: me,
          partnershipId: partnershipId,
          calendarId: target,
          calendarExists: exists,
          events: events,
          links: links,
          reads: reads.reads,
          markerCopies: reads.markerCopies,
          foundElsewhere: reads.foundElsewhere,
          restoreMissing: restore,
        ),
      );
      if (plan.pause != null) return await _pause(plan.pause!);
      await executor.run(plan.actions);
    } on PhoneSyncAbort catch (abort) {
      return await _pause(abort.reason);
    }
    if (restore && prefs.exportPausedReason != null) {
      // Only now, with the missing copies back, is the pause over: a resume
      // that could not run stays paused, so no later run can take the
      // missing copies for deletions.
      await _prefs.update(
        (DeviceCalendarPrefs p) => p.copyWith(exportPausedReason: null),
      );
    }
    await _finishRun(executor.counts, now);
  }

  Future<void> _finishRun(PhoneSyncCounts counts, DateTime now) async {
    if (counts.pulledAny) trackPhoneSyncPulled(counts);
    _unreported.addPushes(counts);
    final DeviceCalendarPrefs prefs = await _prefs.read();
    final DateTime? reported = prefs.exportReportedAt;
    final bool due =
        reported == null ||
        now.difference(reported) >= const Duration(hours: 1);
    final bool report = _unreported.pushedAny && due;
    if (report) {
      trackPhoneSyncPushed(_unreported);
      _unreported.resetPushes();
    }
    await _prefs.update(
      (DeviceCalendarPrefs p) => p.copyWith(
        exportLastSyncAt: now,
        exportReportedAt: report ? now : p.exportReportedAt,
      ),
    );
  }

  /// Turns the export on into [target] (or moves it there): creates the
  /// "Oboje" calendar if asked, adopts copies already in the target, then
  /// runs. A move first removes the copies from the old calendar.
  Future<PhoneExportOutcome> enable(PhoneExportTarget target) =>
      _serial(() async {
        try {
          return await _enable(target);
        } finally {
          _setRunning(false);
          await _publish();
        }
      });

  Future<PhoneExportOutcome> _enable(PhoneExportTarget target) async {
    // Without Plus a run would stop before adding anything: a move would
    // only remove the copies.
    if (!_plus.canUsePhoneCalendars) return PhoneExportOutcome.needsPlus;
    if (await _source.access() != DeviceCalendarAccess.granted) {
      return PhoneExportOutcome.permission;
    }
    final DeviceCalendarPrefs before = await _prefs.read();
    List<DeviceCalendarInfo> calendars = await _source.calendars();
    String calendarId;
    switch (target) {
      case NewObojeCalendar():
        try {
          calendarId = await _source.createCalendar(
            obojeCalendarName,
            colorValue: obojeCalendarColor,
          );
        } on DeviceCalendarFailure {
          return PhoneExportOutcome.createFailed;
        }
        calendars = await _source.calendars();
      case ExistingCalendar(calendarId: final String id):
        calendarId = id;
        final DeviceCalendarInfo? info = _find(calendars, id);
        if (info == null || info.readOnly) {
          return PhoneExportOutcome.calendarUnavailable;
        }
    }
    final bool same = before.exportCalendarId == calendarId;
    // The calendar Oboje made stays Oboje's when it is picked again.
    final bool created =
        target is NewObojeCalendar ||
        (same && before.exportCalendarCreatedByApp);
    final bool moving = before.exportEnabled && !same;
    if (moving) await _removeCopies(before);
    await _prefs.update(
      (DeviceCalendarPrefs p) => p.copyWith(
        exportEnabled: true,
        exportCalendarId: calendarId,
        exportCalendarCreatedByApp: created,
        // A pause stays until the first run below has restored the copies.
        exportPausedReason: moving || !before.exportEnabled
            ? null
            : p.exportPausedReason,
      ),
    );
    if (!before.exportEnabled) {
      Analytics.track(
        AnalyticsEvent.phoneCalendarExportToggled,
        props: const <String, Object?>{'on': true},
      );
    }
    final DeviceCalendarInfo? info = _find(calendars, calendarId);
    Analytics.track(
      AnalyticsEvent.phoneCalendarTargetChosen,
      props: <String, Object?>{
        'kind': created ? 'new' : 'existing',
        'account': phoneAccountName(
          info?.account ?? DeviceCalendarAccount.other,
        ),
      },
    );
    _lastPull = _clock.now();
    await _publish();
    try {
      await _run(pull: true, restore: true, scanTarget: true);
    } catch (error) {
      debugPrint('PhoneCalendarSync: first run failed: $error');
    }
    return PhoneExportOutcome.done;
  }

  static DeviceCalendarInfo? _find(List<DeviceCalendarInfo> all, String id) {
    for (final DeviceCalendarInfo c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Turns the export off: removes Oboje's copies from the phone (and the
  /// calendar Oboje created, if nothing else is in it).
  Future<void> disable() => _serial(() async {
    final DeviceCalendarPrefs prefs = await _prefs.read();
    await _removeCopies(prefs);
    await _prefs.update((DeviceCalendarPrefs p) => p.withoutExport());
    if (prefs.exportEnabled) {
      Analytics.track(
        AnalyticsEvent.phoneCalendarExportToggled,
        props: const <String, Object?>{'on': false},
      );
    }
    await _publish();
  });

  /// Turns a paused sync on again: missing copies are added back (never
  /// deleted in Oboje), then it runs as usual. A missing calendar or
  /// permission needs [enable] or a permission prompt first.
  Future<void> resume() => _serial(() async {
    final DeviceCalendarPrefs prefs = await _prefs.read();
    if (prefs.exportPausedReason == null) return;
    // Without Plus nothing could be restored: it stays paused.
    if (!_plus.canUsePhoneCalendars) return _publish();
    Analytics.track(AnalyticsEvent.phoneCalendarResumed);
    _lastPull = _clock.now();
    await _guarded(() => _run(pull: true, restore: true));
  });

  /// Signing out or changing space: removes every copy and link before the
  /// database is wiped. [signOut] also turns the export off (the next
  /// account on this phone starts without it). Never throws.
  Future<void> removeAll({required bool signOut}) => _serial(() async {
    try {
      final DeviceCalendarPrefs prefs = await _prefs.read();
      await _removeCopies(prefs, keepCalendar: !signOut);
      if (signOut) {
        await _prefs.update((DeviceCalendarPrefs p) => p.withoutExport());
      }
    } catch (error) {
      debugPrint('PhoneCalendarSync: removing copies failed: $error');
      await _links.removeAll().catchError((Object _) {});
    }
    await _publish().catchError((Object _) {});
  });

  /// Deletes every linked copy from the phone and every link; then the
  /// calendar Oboje created if it is empty (unless [keepCalendar]).
  Future<void> _removeCopies(
    DeviceCalendarPrefs prefs, {
    bool keepCalendar = false,
  }) async {
    final List<PhoneLink> links = await _links.all();
    final bool granted = await _source.access() == DeviceCalendarAccess.granted;
    if (granted) {
      final PhoneSyncExecutor executor = PhoneSyncExecutor(
        source: _source,
        links: _links,
        events: _events,
        calendarId: prefs.exportCalendarId ?? '',
        partnershipId: '',
        now: _clock.now(),
        me: _current.userId,
        errors: PhoneSyncErrors(),
        onDeleted: (_) {},
      );
      for (final PhoneLink link in links) {
        try {
          await executor.deleteCopy(link, stage: 'delete');
        } on PhoneSyncAbort {
          break;
        }
      }
    }
    await _links.removeAll();
    final String? id = prefs.exportCalendarId;
    if (!granted || keepCalendar || !prefs.exportCalendarCreatedByApp) return;
    if (id == null) return;
    await _deleteCalendarIfEmpty(id);
  }

  Future<void> _deleteCalendarIfEmpty(String id) async {
    final List<DeviceCalendarInfo> calendars = await _source.calendars();
    if (_find(calendars, id) == null) return;
    final DateTime now = _clock.now();
    final List<DeviceEvent> left = await _source.events(
      now.subtract(const Duration(days: 3650)),
      now.add(const Duration(days: 3650)),
      <String>{id},
    );
    if (left.isNotEmpty) return;
    try {
      await _source.deleteCalendar(id);
    } on DeviceCalendarFailure catch (failure) {
      PhoneSyncErrors().report('delete', failure);
    }
  }

  /// "Undo" on a deletion that came from the phone: the event comes back
  /// for both partners, and the next push adds its copy again.
  Future<void> undoDeletion(String eventId) async {
    await _events.restoreEvent(eventId);
    Analytics.track(AnalyticsEvent.phoneCalendarDeleteUndone);
  }
}
