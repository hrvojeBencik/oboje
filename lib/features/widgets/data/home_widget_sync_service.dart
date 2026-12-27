import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart' show HomeWidgetInfo;
import 'package:injectable/injectable.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/db/converters.dart' show RepeatRule;
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/plus/plus_access.dart';
import '../../../core/prefs/hint_store.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/session/last_used_list.dart';
import '../../../core/util/clock.dart';
import '../../calendar/domain/entities/event.dart';
import '../../calendar/domain/event_occurrences.dart';
import '../../calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import '../../lists/domain/entities/list_item.dart';
import '../../lists/domain/entities/shopping_list.dart';
import '../../lists/domain/usecases/watch_items_use_case.dart';
import '../../lists/domain/usecases/watch_lists_use_case.dart';
import '../../session/presentation/bloc/session_cubit.dart';
import '../../session/presentation/bloc/session_state.dart';
import '../domain/widget_snapshot.dart';
import 'home_widget_writer.dart';

/// Keeps the home-screen widgets' snapshot (see [WidgetSnapshot]) current.
///
/// While a partnership is active it watches the upcoming events, the lists
/// and the open items of the list the widget shows (the most recently used
/// one, else the most recently updated), and hands a rebuilt snapshot to
/// [HomeWidgetWriter], which debounces.
/// The app being paused writes immediately. Without a partnership the
/// snapshot says "not paired"; on sign-out (including account deletion)
/// it is removed.
///
/// Started once from `main.dart`, after `SessionCubit.start`.
@lazySingleton
class HomeWidgetSyncService with WidgetsBindingObserver {
  HomeWidgetSyncService(
    this._session,
    this._writer,
    this._watchUpcoming,
    this._watchLists,
    this._watchItems,
    this._lastUsedList,
    this._current,
    this._locale,
    this._clock,
    this._plus,
    this._hints,
  );

  final SessionCubit _session;
  final HomeWidgetWriter _writer;
  final WatchUpcomingEventsUseCase _watchUpcoming;
  final WatchListsUseCase _watchLists;
  final WatchItemsUseCase _watchItems;
  final LastUsedList _lastUsedList;
  final CurrentPartnership _current;
  final LocaleCubit _locale;
  final Clock _clock;
  final PlusAccess _plus;
  final HintStore _hints;

  bool _started = false;
  bool _reportingInstalled = false;
  String? _attachedPartnershipId;
  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<List<Event>>? _eventsSub;
  StreamSubscription<List<ShoppingList>>? _listsSub;
  StreamSubscription<List<ListItem>>? _itemsSub;
  StreamSubscription<Locale?>? _localeSub;

  List<Event>? _events;
  List<ShoppingList>? _lists;
  String? _itemsListId;
  List<ListItem>? _items;

  /// Subscribes to the session. Idempotent.
  void start() {
    if (_started) return;
    _started = true;
    unawaited(_writer.init());
    WidgetsBinding.instance.addObserver(this);
    _localeSub = _locale.stream.listen((_) => _schedule());
    _plus.listenable.addListener(_schedule);
    _current.partnerIdListenable.addListener(_schedule);
    _sessionSub = _session.stream.listen(_onSession);
    _onSession(_session.state);
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _plus.listenable.removeListener(_schedule);
    _current.partnerIdListenable.removeListener(_schedule);
    await _sessionSub?.cancel();
    await _localeSub?.cancel();
    await _detach();
    _writer.dispose();
  }

  void _onSession(SessionState state) {
    switch (state) {
      case SessionInvite() || SessionReady():
        unawaited(_attach());
      case SessionSignedOut():
        unawaited(_detach());
        unawaited(_writer.clear());
      case SessionSettingUp() || SessionNeedsProfile() || SessionGuestData():
        unawaited(_detach());
        _writer.schedule(() => _encode(const _Unpaired()));
        unawaited(_writer.flush());
      case SessionLoading() || SessionOffline():
        // Nothing known yet: keep whatever the widgets already show.
        break;
    }
  }

  Future<void> _attach() async {
    final String? partnershipId = _current.partnershipId;
    if (partnershipId == null || partnershipId == _attachedPartnershipId) {
      return;
    }
    await _detach();
    _attachedPartnershipId = partnershipId;
    final DateTime now = _clock.now();
    _eventsSub = _watchUpcoming(DateTime(now.year, now.month, now.day))
        .listen((List<Event> events) {
          _events = events;
          _schedule();
        }, onError: _onError);
    _listsSub = _watchLists().listen((List<ShoppingList> lists) {
      _lists = lists;
      _followList();
    }, onError: _onError);
    _lastUsedList.listenable.addListener(_followList);
  }

  Future<void> _detach() async {
    _attachedPartnershipId = null;
    _lastUsedList.listenable.removeListener(_followList);
    await _eventsSub?.cancel();
    await _listsSub?.cancel();
    await _itemsSub?.cancel();
    _eventsSub = _listsSub = _itemsSub = null;
    _events = null;
    _lists = null;
    _itemsListId = null;
    _items = null;
  }

  void _onError(Object error, StackTrace stackTrace) {
    debugPrint('HomeWidgetSyncService: stream error: $error');
  }

  /// The list the widget shows: the last used one if it still exists,
  /// else the most recently updated.
  ShoppingList? _chosenList() {
    final List<ShoppingList>? lists = _lists;
    if (lists == null || lists.isEmpty) return null;
    final String? lastUsed = _lastUsedList.listId;
    for (final ShoppingList list in lists) {
      if (list.id == lastUsed) return list;
    }
    return lists.reduce(
      (ShoppingList a, ShoppingList b) =>
          b.updatedAt.isAfter(a.updatedAt) ? b : a,
    );
  }

  /// Re-subscribes to the open items when the chosen list changed.
  void _followList() {
    final String? id = _chosenList()?.id;
    if (id != _itemsListId) {
      _itemsListId = id;
      _items = null;
      unawaited(_itemsSub?.cancel());
      _itemsSub = null;
      if (id != null) {
        _itemsSub = _watchItems(id).listen((List<ListItem> items) {
          if (_itemsListId != id) return;
          _items = items;
          _schedule();
        }, onError: _onError);
      }
    }
    _schedule();
  }

  void _schedule() {
    if (_attachedPartnershipId == null) return;
    // Wait until everything the snapshot needs has arrived at least once,
    // so a half-loaded state never reads as "no dates" or "no lists".
    if (_events == null || _lists == null) return;
    if (_itemsListId != null && _items == null) return;
    _writer.schedule(
      () => _encode(_Paired(this)),
      onWritten: _reportInstalledWidgets,
    );
  }

  void _reportInstalledWidgets() {
    if (_reportingInstalled || _attachedPartnershipId == null) return;
    _reportingInstalled = true;
    unawaited(_doReportInstalledWidgets());
  }

  Future<void> _doReportInstalledWidgets() async {
    try {
      final DateTime now = _clock.now();
      final String day =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final String key = 'widgets_installed_$day';
      if (await _hints.isClaimed(key)) return;
      final List<HomeWidgetInfo>? installed = await _writer
          .getInstalledWidgets();
      if (installed == null) return;
      if (!await _hints.claim(key)) return;
      Analytics.track(
        AnalyticsEvent.widgetsInstalled,
        props: installedWidgetCounts(installed),
      );
    } catch (_) {
      // Never block or throw.
    } finally {
      _reportingInstalled = false;
    }
  }

  /// Rewrites the snapshot right away, e.g. when the app goes to the
  /// background (also refreshes the countdown text for the new day).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      _schedule();
      unawaited(_writer.flush());
    }
  }

  String _encode(_Source source) {
    final Locale locale = resolveAppLocale(<Locale>[
      _locale.state ?? PlatformDispatcher.instance.locale,
    ], AppLocalizations.supportedLocales);
    final AppLocalizations l10n = lookupAppLocalizations(locale);
    final DateTime now = _clock.now();
    return WidgetSnapshot.encode(source.input(now), l10n);
  }

  WidgetInput _pairedInput(DateTime now) {
    final DateTime startOfToday = DateTime(now.year, now.month, now.day);
    final DateTime horizon = DateTime(now.year + 2, now.month, now.day);
    final DateTime farFuture = DateTime(now.year + 100);
    final String? me = _current.userId;
    final List<EventOccurrence> upcoming = <EventOccurrence>[];
    for (final Event event in _events ?? const <Event>[]) {
      if (event.isPersonal && event.createdBy != me) continue;
      final DateTime from = event.allDay ? startOfToday : now;
      int added = 0;
      for (final EventOccurrence o in occurrencesInRange(
        event,
        from,
        event.repeatRule == RepeatRule.never ? farFuture : horizon,
        maxOccurrences: widgetMaxEvents + 2,
      )) {
        // Something over several days stays until it ends; a timed event
        // within one day leaves once it has started.
        final bool active =
            event.allDay || o.isMultiDay || !o.start.isBefore(now);
        if (!active) continue;
        upcoming.add(o);
        if (++added >= widgetMaxEvents) break;
      }
    }
    upcoming.sort((EventOccurrence a, EventOccurrence b) {
      final int byDay = a.firstDay.compareTo(b.firstDay);
      if (byDay != 0) return byDay;
      if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
      return a.start.compareTo(b.start);
    });
    final ShoppingList? list = _chosenList();
    final List<ListItem> open = <ListItem>[
      for (final ListItem item in _items ?? const <ListItem>[])
        if (!item.isChecked) item,
    ]..sort((ListItem a, ListItem b) => a.position.compareTo(b.position));
    return WidgetInput(
      paired: true,
      solo: _current.isSolo,
      locked: !_plus.canUseWidgets,
      now: now,
      events: <WidgetEventInput>[
        for (final EventOccurrence o in upcoming.take(widgetMaxEvents))
          (
            id: o.event.id,
            title: o.event.title,
            startsAt: o.start,
            // The snapshot turns a timed end into its last day itself.
            endsAt: !o.isMultiDay
                ? null
                : o.allDay
                ? o.lastDay
                : o.end,
            allDay: o.allDay,
            location: o.event.location,
            personal: o.event.isPersonal,
          ),
      ],
      list: list == null
          ? null
          : (
              id: list.id,
              name: list.name,
              openItems: <String>[for (final ListItem i in open) i.text],
            ),
    );
  }
}

sealed class _Source {
  const _Source();
  WidgetInput input(DateTime now);
}

class _Unpaired extends _Source {
  const _Unpaired();
  @override
  WidgetInput input(DateTime now) => WidgetInput(paired: false, now: now);
}

class _Paired extends _Source {
  const _Paired(this._service);
  final HomeWidgetSyncService _service;
  @override
  WidgetInput input(DateTime now) => _service._pairedInput(now);
}
