import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/root_navigator.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../calendar/presentation/widgets/add_event_sheet.dart';
import '../../finance/presentation/widgets/add_transaction_sheet.dart';
import '../../lists/presentation/widgets/quick_add_item_sheet.dart';
import '../domain/app_action_ui.dart';

/// [AppActionUi] on the real app: sheets and routes are opened through
/// [RootNavigator]'s overlay context, so no widget has to host them.
@LazySingleton(as: AppActionUi)
class RootAppActionUi implements AppActionUi {
  RootAppActionUi(this._rootNavigator, this._router);

  final RootNavigator _rootNavigator;
  final AppRouter _router;

  /// The lists tab in `HomeShellScreen`'s `AutoTabsRouter`.
  static const int _listsTabIndex = 1;
  static const int _financeTabIndex = 2;
  static const int _calendarTabIndex = 3;

  static const Duration _pollInterval = Duration(milliseconds: 100);
  static const Duration _readyTimeout = Duration(seconds: 10);

  bool get _ready =>
      _rootNavigator.overlayContext != null &&
      _router.current.name == HomeShellRoute.name;

  @override
  Future<void> waitUntilReady() async {
    final Stopwatch watch = Stopwatch()..start();
    while (!_ready && watch.elapsed < _readyTimeout) {
      await Future<void>.delayed(_pollInterval);
    }
  }

  @override
  void showAddItemSheet() {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context != null) unawaited(showQuickAddItemSheet(context));
  }

  @override
  void showExpenseSheet() {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context != null) unawaited(showAddTransactionSheet(context));
  }

  @override
  void showEventSheet() {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context != null) unawaited(showAddEventSheet(context));
  }

  @override
  void openShopping(String listId) {
    unawaited(_router.push(ShoppingModeRoute(listId: listId)));
  }

  @override
  void openListsTab() {
    _router.popUntilRouteWithName(HomeShellRoute.name);
    _router
        .innerRouterOf<TabsRouter>(HomeShellRoute.name)
        ?.setActiveIndex(_listsTabIndex);
  }

  void _showTab(int index) {
    _router.popUntilRouteWithName(HomeShellRoute.name);
    _router
        .innerRouterOf<TabsRouter>(HomeShellRoute.name)
        ?.setActiveIndex(index);
  }

  @override
  void openList(String listId) {
    _showTab(_listsTabIndex);
    unawaited(_router.push(ListDetailRoute(listId: listId)));
  }

  @override
  void openFinanceTab() => _showTab(_financeTabIndex);

  @override
  void openCalendarTab() => _showTab(_calendarTabIndex);

  @override
  void openEvent(String eventId) {
    _showTab(_calendarTabIndex);
    unawaited(_router.push(EventDetailRoute(eventId: eventId)));
  }

  @override
  void toastItemAdded({required String item, required String list}) {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppSnackBarContent(
          message: AppLocalizations.of(context).deepLinkItemAdded(item, list),
          confirm: true,
        ),
      ),
    );
  }
}
