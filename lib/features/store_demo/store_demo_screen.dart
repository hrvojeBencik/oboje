import 'package:auto_route/auto_route.dart';

import '../../core/router/app_router.dart';
import 'store_demo_ids.dart';

/// The screens `--dart-define=STORE_DEMO_SCREEN=<name>` can open directly,
/// for automated screenshots.
enum StoreDemoScreen {
  /// The Home tab (the default landing screen).
  home,

  /// Groceries list detail.
  list,

  /// Shopping mode on Groceries.
  shopping,

  /// The Money tab.
  money,

  /// The monthly spending overview.
  overview,

  /// The add-expense sheet with 42,80 typed and Groceries chosen.
  expense,

  /// The Calendar tab (week strip and agenda).
  calendar,

  /// The Rome fund detail.
  goal,

  /// The Oboje Plus paywall over Home, with demo prices (for the App Store
  /// subscription review screenshot).
  paywall;

  /// The screen called [name], or `null` for an empty or unknown name.
  static StoreDemoScreen? parse(String name) {
    for (final StoreDemoScreen s in StoreDemoScreen.values) {
      if (s.name == name) return s;
    }
    return null;
  }

  /// Whether the add-expense sheet is opened on top of [routes].
  bool get opensExpenseSheet => this == StoreDemoScreen.expense;

  /// Whether the Plus paywall is opened on top of [routes].
  bool get opensPaywall => this == StoreDemoScreen.paywall;

  /// The route stack that shows this screen.
  List<PageRouteInfo> get routes => switch (this) {
    StoreDemoScreen.home || StoreDemoScreen.paywall => [const HomeShellRoute()],
    StoreDemoScreen.list => [
      const HomeShellRoute(),
      ListDetailRoute(listId: StoreDemoIds.groceriesList),
    ],
    StoreDemoScreen.shopping => [
      const HomeShellRoute(),
      ListDetailRoute(listId: StoreDemoIds.groceriesList),
      ShoppingModeRoute(listId: StoreDemoIds.groceriesList),
    ],
    StoreDemoScreen.money || StoreDemoScreen.expense => [
      const HomeShellRoute(children: [FinanceRoute()]),
    ],
    StoreDemoScreen.overview => [
      const HomeShellRoute(children: [FinanceRoute()]),
      SpendingOverviewRoute(),
    ],
    StoreDemoScreen.calendar => [
      const HomeShellRoute(children: [CalendarRoute()]),
    ],
    StoreDemoScreen.goal => [
      const HomeShellRoute(children: [FinanceRoute()]),
      FundDetailRoute(fundId: StoreDemoIds.romeFund),
    ],
  };
}
