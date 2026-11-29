import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart' show debugPrint, listEquals;
import 'package:injectable/injectable.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../lists/domain/entities/shopping_list.dart';
import '../../lists/domain/usecases/watch_lists_use_case.dart';
import '../../session/presentation/bloc/session_cubit.dart';
import '../../session/presentation/bloc/session_state.dart';
import '../domain/app_action.dart';
import '../domain/app_action_dispatcher.dart';
import 'quick_actions_gateway.dart';
import '../domain/app_action_analytics.dart';

/// Keeps the home screen quick actions (long-press the app icon) in sync
/// and routes taps to [AppActionDispatcher].
///
/// The four shortcuts are shown while the user is in their space (alone or
/// with a partner), with titles in the app's current language; "Start
/// shopping" only while some list has unchecked items. They are removed
/// when the user signs out or has no space yet. While the session is still loading nothing is changed, so the
/// shortcuts from the last run stay available during a cold start.
///
/// [start] runs once from `main.dart`, before `runApp`, so a cold-start
/// tap (delivered by the plugin as soon as it is initialised) is never
/// missed; the dispatcher waits for the session to be ready.
@lazySingleton
class QuickActionsService {
  QuickActionsService(
    this._gateway,
    this._dispatcher,
    this._session,
    this._watchLists,
    this._localeCubit,
  );

  final QuickActionsGateway _gateway;
  final AppActionDispatcher _dispatcher;
  final SessionCubit _session;
  final WatchListsUseCase _watchLists;
  final LocaleCubit _localeCubit;

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<Locale?>? _localeSub;
  StreamSubscription<List<ShoppingList>>? _listsSub;
  List<ShoppingList> _lists = const <ShoppingList>[];
  bool _paired = false;
  List<QuickActionItem>? _applied;

  void start() {
    if (_sessionSub != null) return;
    unawaited(_initialize());
    _sessionSub = _session.stream.listen(_onSession);
    _localeSub = _localeCubit.stream.listen((_) => _sync());
    _onSession(_session.state);
  }

  Future<void> _initialize() async {
    try {
      await _gateway.initialize(_onTap);
    } catch (error) {
      debugPrint('QuickActionsService: initialize failed: $error');
    }
  }

  void _onTap(String type) {
    final AppAction? action = QuickActionType.toAction(type);
    if (action == null) return;
    trackAppAction(action, source: 'quick_action');
    unawaited(_dispatcher.dispatch(action));
  }

  void _onSession(SessionState state) {
    if (state is SessionLoading || state is SessionOffline) return;
    final bool paired = state is SessionReady;
    if (paired && _listsSub != null) return;
    if (!paired && !_paired && _applied != null) return;
    _paired = paired;
    unawaited(_listsSub?.cancel());
    _listsSub = null;
    _lists = const <ShoppingList>[];
    if (paired) {
      _listsSub = _watchLists().listen((List<ShoppingList> lists) {
        _lists = lists;
        _sync();
      });
    }
    _sync();
  }

  void _sync() {
    if (!_paired) {
      // An empty list means "cleared"; `null` means "not touched yet", so
      // stale shortcuts from a previous run are removed once.
      if (_applied != null && _applied!.isEmpty) return;
      _applied = const <QuickActionItem>[];
      unawaited(_guard(_gateway.clear));
      return;
    }
    final List<QuickActionItem> next = _build();
    if (_applied != null && listEquals(_applied, next)) return;
    _applied = next;
    unawaited(_guard(() => _gateway.setItems(next)));
  }

  Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } catch (error) {
      debugPrint('QuickActionsService: $error');
    }
  }

  List<QuickActionItem> _build() {
    final AppLocalizations l10n = lookupAppLocalizations(_locale());
    return <QuickActionItem>[
      QuickActionItem(
        type: QuickActionType.addItem,
        title: l10n.shortcutAddToList,
        icon: 'shortcut_add_item',
      ),
      QuickActionItem(
        type: QuickActionType.logExpense,
        title: l10n.shortcutLogExpense,
        icon: 'shortcut_expense',
      ),
      QuickActionItem(
        type: QuickActionType.addEvent,
        title: l10n.shortcutAddEvent,
        icon: 'shortcut_event',
      ),
      if (_lists.any((ShoppingList l) => l.openCount > 0))
        QuickActionItem(
          type: QuickActionType.startShopping,
          title: l10n.shortcutStartShopping,
          icon: 'shortcut_shopping',
        ),
    ];
  }

  Locale _locale() {
    final Locale chosen =
        _localeCubit.state ?? PlatformDispatcher.instance.locale;
    return chosen.languageCode == 'hr'
        ? const Locale('hr')
        : const Locale('en');
  }

  Future<void> dispose() async {
    await _sessionSub?.cancel();
    await _localeSub?.cancel();
    await _listsSub?.cancel();
    _sessionSub = null;
  }
}
