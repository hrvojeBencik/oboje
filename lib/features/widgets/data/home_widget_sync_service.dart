import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/plus/plus_access.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/session/last_used_list.dart';
import '../../../core/util/clock.dart';
import '../../calendar/domain/entities/event.dart';
import '../../calendar/domain/event_occurrences.dart';
import '../../calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import '../../finance/domain/balance.dart';
import '../../finance/domain/usecases/watch_running_balance_use_case.dart';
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
/// While a partnership is active it watches the running balance, the
/// upcoming events, the lists and the open items of the list the widget
/// shows (the most recently used one, else the most recently updated),
/// and hands a rebuilt snapshot to [HomeWidgetWriter], which debounces.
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
    this._watchBalance,
    this._watchUpcoming,
    this._watchLists,
    this._watchItems,
    this._lastUsedList,
    this._current,
    this._db,
    this._locale,
    this._clock,
    this._plus,
  );

  final SessionCubit _session;
  final HomeWidgetWriter _writer;
  final WatchRunningBalanceUseCase _watchBalance;
  final WatchUpcomingEventsUseCase _watchUpcoming;
  final WatchListsUseCase _watchLists;
  final WatchItemsUseCase _watchItems;
  final LastUsedList _lastUsedList;
  final CurrentPartnership _current;
  final AppDatabase _db;
  final LocaleCubit _locale;
  final Clock _clock;
  final PlusAccess _plus;

  bool _started = false;
  String? _attachedPartnershipId;
  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<RunningBalance>? _balanceSub;
  StreamSubscription<List<Event>>? _eventsSub;
  StreamSubscription<List<ShoppingList>>? _listsSub;
  StreamSubscription<List<ListItem>>? _itemsSub;
  StreamSubscription<Locale?>? _localeSub;
  StreamSubscription<ProfileRow?>? _partnerSub;

  RunningBalance? _balance;
  List<Event>? _events;
  List<ShoppingList>? _lists;
  String? _itemsListId;
  List<ListItem>? _items;
  String? _partnerName;

  /// Subscribes to the session. Idempotent.
  void start() {
    if (_started) return;
    _started = true;
    unawaited(_writer.init());
    WidgetsBinding.instance.addObserver(this);
    _localeSub = _locale.stream.listen((_) => _schedule());
    _plus.listenable.addListener(_schedule);
    _sessionSub = _session.stream.listen(_onSession);
    _onSession(_session.state);
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _plus.listenable.removeListener(_schedule);
    await _sessionSub?.cancel();
    await _localeSub?.cancel();
    await _detach();
    _writer.dispose();
  }

  void _onSession(SessionState state) {
    switch (state) {
      case SessionReady():
        unawaited(_attach());
      case SessionSignedOut():
        unawaited(_detach());
        unawaited(_writer.clear());
      case SessionNeedsPartner() || SessionNeedsProfile():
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
    _balanceSub = _watchBalance().listen((RunningBalance b) {
      _balance = b;
      _schedule();
    }, onError: _onError);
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
    _current.currencyListenable.addListener(_schedule);
    // Watched, not read once: right after pairing the partner's profile
    // is still being mirrored into Drift (see `SessionCubit`).
    final String? partnerId = _current.partnerId;
    if (partnerId != null) {
      _partnerSub = _db.partnershipDao.watchProfile(partnerId).listen((
        ProfileRow? partner,
      ) {
        if (_attachedPartnershipId != partnershipId) return;
        if (partner?.displayName == _partnerName) return;
        _partnerName = partner?.displayName;
        _schedule();
      }, onError: _onError);
    }
  }

  Future<void> _detach() async {
    _attachedPartnershipId = null;
    _lastUsedList.listenable.removeListener(_followList);
    _current.currencyListenable.removeListener(_schedule);
    await _balanceSub?.cancel();
    await _eventsSub?.cancel();
    await _listsSub?.cancel();
    await _itemsSub?.cancel();
    await _partnerSub?.cancel();
    _balanceSub = _eventsSub = _listsSub = _itemsSub = null;
    _partnerSub = null;
    _balance = null;
    _events = null;
    _lists = null;
    _itemsListId = null;
    _items = null;
    _partnerName = null;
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
    // so a half-loaded state never reads as "all square" or "no lists".
    if (_balance == null || _events == null || _lists == null) return;
    if (_itemsListId != null && _items == null) return;
    _writer.schedule(() => _encode(_Paired(this)));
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
    final Locale locale = _locale.state ?? PlatformDispatcher.instance.locale;
    final AppLocalizations l10n = lookupAppLocalizations(
      Locale(locale.languageCode == 'hr' ? 'hr' : 'en'),
    );
    final DateTime now = _clock.now();
    return WidgetSnapshot.encode(source.input(now), l10n);
  }

  WidgetInput _pairedInput(DateTime now) {
    WidgetEventInput? next;
    DateTime? nextStart;
    for (final Event event in _events ?? const <Event>[]) {
      final EventOccurrence? o = nextOccurrence(event, now);
      if (o == null) continue;
      if (nextStart == null || o.start.isBefore(nextStart)) {
        nextStart = o.start;
        next = (title: event.title, startsAt: o.start, allDay: event.allDay);
      }
    }
    final ShoppingList? list = _chosenList();
    final List<ListItem> open = <ListItem>[
      for (final ListItem item in _items ?? const <ListItem>[])
        if (!item.isChecked) item,
    ]..sort((ListItem a, ListItem b) => a.position.compareTo(b.position));
    return WidgetInput(
      paired: true,
      locked: !_plus.canUseWidgets,
      now: now,
      partnerName: _partnerName,
      balance: _balance?.amount ?? 0,
      currency: _current.currency ?? 'EUR',
      nextEvent: next,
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
