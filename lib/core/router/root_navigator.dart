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
