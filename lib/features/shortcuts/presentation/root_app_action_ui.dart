import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/plus/plus_access.dart';
import '../../../core/plus/plus_feature.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/root_navigator.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../calendar/presentation/widgets/add_event_sheet.dart';
import '../../finance/presentation/widgets/add_transaction_sheet.dart';
import '../../lists/presentation/widgets/quick_add_item_sheet.dart';
import '../../plus/presentation/plus_gate.dart';
import '../domain/app_action_ui.dart';

/// What opening shopping mode for a list does, given the page on top.
enum ShoppingNavigation { push, replace, none }

/// Opening shopping mode must be idempotent: a widget cold start can deliver
/// the same request twice, and a second page would need two taps to close.
@visibleForTesting
ShoppingNavigation shoppingNavigation(
  String topRouteName,
  Object? topRouteArgs,
  String listId,
) {
  if (topRouteName != ShoppingModeRoute.name) return ShoppingNavigation.push;
  final bool sameList =
      topRouteArgs is ShoppingModeRouteArgs && topRouteArgs.listId == listId;
  return sameList ? ShoppingNavigation.none : ShoppingNavigation.replace;
}

/// [AppActionUi] on the real app: sheets and routes are opened through
/// [RootNavigator]'s overlay context, so no widget has to host them.
@LazySingleton(as: AppActionUi)
class RootAppActionUi implements AppActionUi {
  RootAppActionUi(this._rootNavigator, this._router, this._plus);

  final RootNavigator _rootNavigator;
  final AppRouter _router;
  final PlusAccess _plus;

  /// The lists tab in `HomeShellScreen`'s `AutoTabsRouter`.
  static const int _listsTabIndex = 1;
  static const int _financeTabIndex = 2;
  static const int _calendarTabIndex = 3;

  static const Duration _pollInterval = Duration(milliseconds: 100);
  static const Duration _readyTimeout = Duration(seconds: 10);

  /// The home shell only has to be in the stack, not on top: with Settings or
  /// a list open above it, a tapped notification or widget must act at once.
  bool get _ready =>
      _rootNavigator.overlayContext != null &&
      _router.stackData.any(
        (RouteData<dynamic> r) => r.name == HomeShellRoute.name,
      );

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
    final RouteData<dynamic> top = _router.current;
    switch (shoppingNavigation(top.name, top.args, listId)) {
      case ShoppingNavigation.none:
        return;
      case ShoppingNavigation.replace:
        unawaited(_router.replace(ShoppingModeRoute(listId: listId)));
      case ShoppingNavigation.push:
        unawaited(_router.push(ShoppingModeRoute(listId: listId)));
    }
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
  void openHomeTab() => _showTab(0);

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
  void openWeeklyCheckin() {
    _router.popUntilRouteWithName(HomeShellRoute.name);
    unawaited(_router.push(const WeeklyCheckinRoute()));
  }

  @override
  void openReceipts({String? transactionId}) {
    _showTab(_financeTabIndex);
    if (!_plus.canUseReceipts) {
      final BuildContext? context = _rootNavigator.overlayContext;
      if (context != null) {
        unawaited(showPlusPaywall(context, feature: PlusFeature.receipts));
      }
      return;
    }
    unawaited(
      _router.push(
        ReceiptsRoute(
          source: 'notification',
          initialTransactionId: transactionId,
        ),
      ),
    );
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
