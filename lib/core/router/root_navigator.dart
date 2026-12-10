import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

/// Holds the `GlobalKey<NavigatorState>` handed to `AppRouter` (via
/// `RegisterModule`) so a singleton with no `BuildContext` of its own —
/// currently only
/// `PurchaseToExpenseBridge` (../../features/finance/data/purchase_to_expense_bridge.dart)
/// — can still reach one: `navigatorKey.currentContext` resolves to the
/// root `Navigator`'s context once the app has rendered a first frame,
/// which is enough to open a `ScaffoldMessenger` SnackBar or push a
/// sheet from outside the widget tree.
@lazySingleton
class RootNavigator {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Tracks modal bottom sheets and dialogs open anywhere in the app, so
  /// `PurchaseToExpenseBridge` can defer showing its SnackBar until none
  /// are on top of it — see [PopupRouteObserver]'s own doc for why a
  /// SnackBar shown from [overlayContext] while one is open would
  /// otherwise render underneath it. Registered on every `Navigator`
  /// (root and nested) via `ObojeApp`'s
  /// `AppRouter.config(navigatorObservers: () => [rootNavigator.observer])`
  /// — auto_route calls that builder again for each nested
  /// `AutoRouter`/`AutoTabsRouter`, and re-registering this single
  /// instance on more than one `Navigator` is fine: its callbacks are
  /// just invoked by whichever `Navigator` it's attached to.
  final PopupRouteObserver observer = PopupRouteObserver();

  /// A usable [BuildContext] for showing a SnackBar, dialog or route from
  /// outside the widget tree, or `null` before the first frame attaches
  /// [navigatorKey].
  ///
  /// Deliberately not `navigatorKey.currentContext` (the root `Navigator`
  /// widget's own element): `Navigator.of(context)` searches strict
  /// ancestors, so passing the Navigator's own context to something that
  /// pushes onto it (e.g. `showModalBottomSheet`) fails to find it as its
  /// own ancestor. The `Overlay` the Navigator builds for its routes sits
  /// just inside it, so its context resolves back to this Navigator —
  /// while still being a descendant of `MaterialApp`'s `ScaffoldMessenger`
  /// and `Localizations`, so `ScaffoldMessenger.of`/`AppLocalizations.of`
  /// keep working from it too.
  BuildContext? get overlayContext =>
      navigatorKey.currentState?.overlay?.context;
}

/// A [NavigatorObserver] that counts open [PopupRoute]s (modal bottom
/// sheets via [ModalBottomSheetRoute], dialogs via `RawDialogRoute`) across
/// every navigator it's registered on.
///
/// A SnackBar shown on the root `ScaffoldMessenger` while a modal bottom
/// sheet is open renders underneath that sheet's route and auto-dismisses
/// before the sheet closes, so the user never sees it. [popupOnTop] lets a
/// caller with no `BuildContext` of its own (so it can't just check
/// `ModalRoute.of(context)`) know to hold off, and [popupsCleared] tells it
/// when it's safe to show the SnackBar instead.
class PopupRouteObserver extends NavigatorObserver {
  int _count = 0;
  final StreamController<void> _popupsCleared =
      StreamController<void>.broadcast();

  /// Whether at least one [PopupRoute] is currently open, on this or any
  /// other navigator this observer is registered on.
  bool get popupOnTop => _count > 0;

  /// Emits once every time the last open [PopupRoute] closes (the count
  /// drops from one back to zero).
  Stream<void> get popupsCleared => _popupsCleared.stream;

  /// Completes once no [PopupRoute] is open; at once when none is.
  Future<void> whenNoPopup() async {
    while (popupOnTop) {
      await popupsCleared.first;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) _count++;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onClosed(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _onClosed(route);

  void _onClosed(Route<dynamic> route) {
    if (route is! PopupRoute || _count == 0) return;
    _count--;
    if (_count == 0) _popupsCleared.add(null);
  }
}
