import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/session/last_used_list.dart';
import '../../lists/domain/entities/shopping_list.dart';
import '../../lists/domain/usecases/add_item_use_case.dart';
import '../../lists/domain/usecases/watch_lists_use_case.dart';
import '../../session/presentation/bloc/session_cubit.dart';
import '../../session/presentation/bloc/session_state.dart';
import 'app_action.dart';
import 'app_action_ui.dart';

/// Performs an [AppAction] once the user is signed in and in their space
/// (alone or with a partner).
///
/// While the session is still loading (a cold start from a quick action
/// or a link) it waits for it; if the user turns out to be signed out or
/// still setting up, the action is dropped and the normal flow (welcome,
/// profile, invite step) carries on untouched.
@lazySingleton
class AppActionDispatcher {
  AppActionDispatcher(
    this._session,
    this._watchLists,
    this._addItem,
    this._lastUsedList,
    this._ui,
  );

  final SessionCubit _session;
  final WatchListsUseCase _watchLists;
  final AddItemUseCase _addItem;
  final LastUsedList _lastUsedList;
  final AppActionUi _ui;

  int _pendingCount = 0;

  /// True while a deep link, quick action or notification action is waiting
  /// for the UI or executing, so launch sheets (e.g. What's new) hold off.
  bool get hasPendingAction => _pendingCount > 0;

  /// How long to wait for the session to settle. `static` so tests can
  /// shorten it.
  static Duration sessionTimeout = const Duration(seconds: 20);

  /// Runs [action]; returns whether it was performed.
  Future<bool> dispatch(AppAction action) async {
    _pendingCount++;
    try {
      if (!await _awaitReady()) return false;
      await _ui.waitUntilReady();
      switch (action) {
        case AddItemAction(:final String? text, :final String? listId):
          await _addItemAction(text, listId);
        case LogExpenseAction():
          _ui.showExpenseSheet();
        case AddEventAction():
          _ui.showEventSheet();
        case StartShoppingAction(:final String? listId):
          await _startShopping(listId);
        case OpenListAction(:final String listId):
          _ui.openList(listId);
        case OpenHomeAction():
          _ui.openHomeTab();
        case OpenFinanceAction():
          _ui.openFinanceTab();
        case OpenCheckinAction():
          Analytics.track(
            AnalyticsEvent.checkinOpened,
            props: const <String, Object?>{'source': 'notification'},
          );
          _ui.openWeeklyCheckin();
        case OpenReceiptsAction(:final String? transactionId):
          _ui.openReceipts(transactionId: transactionId);
        case OpenCalendarAction(:final String? eventId):
          if (eventId == null) {
            _ui.openCalendarTab();
          } else {
            _ui.openEvent(eventId);
          }
      }
      return true;
    } finally {
      _pendingCount--;
    }
  }

  Future<bool> _awaitReady() async {
    SessionState state = _session.state;
    if (state is SessionLoading || state is SessionOffline) {
      try {
        state = await _session.stream
            .firstWhere(
              (SessionState s) => s is! SessionLoading && s is! SessionOffline,
            )
            .timeout(sessionTimeout);
      } on TimeoutException {
        return false;
      }
    }
    return state is SessionReady;
  }

  Future<void> _addItemAction(String? text, String? listId) async {
    final List<ShoppingList> lists = await _watchLists().first;
    if (lists.isEmpty) {
      _ui.openListsTab();
      return;
    }
    if (text == null) {
      _ui.showAddItemSheet();
      return;
    }
    final ShoppingList? target = listId != null
        ? _byId(lists, listId)
        : _mostRecent(lists);
    if (target == null) {
      // An unknown list id: let the user pick instead of guessing.
      _ui.showAddItemSheet();
      return;
    }
    await _addItem(target.id, text);
    _lastUsedList.set(target.id);
    _ui.toastItemAdded(item: text, list: target.name);
  }

  Future<void> _startShopping(String? listId) async {
    final List<ShoppingList> lists = await _watchLists().first;
    final ShoppingList? target = listId != null
        ? _byId(lists, listId)
        : _mostRecent(
            lists.where((ShoppingList l) => l.openCount > 0).toList(),
          );
    if (target == null) {
      _ui.openListsTab();
      return;
    }
    _ui.openShopping(target.id);
  }

  ShoppingList? _byId(List<ShoppingList> lists, String id) {
    for (final ShoppingList l in lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// The last-used list if it is among [lists], else the most recently
  /// updated one (the same rule the quick-add sheet uses).
  ShoppingList? _mostRecent(List<ShoppingList> lists) {
    if (lists.isEmpty) return null;
    final String? lastUsed = _lastUsedList.listId;
    if (lastUsed != null) {
      final ShoppingList? last = _byId(lists, lastUsed);
      if (last != null) return last;
    }
    return lists.reduce(
      (ShoppingList a, ShoppingList b) =>
          b.updatedAt.isAfter(a.updatedAt) ? b : a,
    );
  }
}
