import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/features/shortcuts/presentation/root_app_action_ui.dart';

void main() {
  test('pushes shopping mode when another page is on top', () {
    expect(
      shoppingNavigation(HomeShellRoute.name, null, 'a'),
      ShoppingNavigation.push,
    );
  });

  test('does nothing when shopping mode for the same list is on top', () {
    expect(
      shoppingNavigation(
        ShoppingModeRoute.name,
        const ShoppingModeRouteArgs(listId: 'a'),
        'a',
      ),
      ShoppingNavigation.none,
    );
  });

  test('replaces shopping mode that is open for another list', () {
    expect(
      shoppingNavigation(
        ShoppingModeRoute.name,
        const ShoppingModeRouteArgs(listId: 'b'),
        'a',
      ),
      ShoppingNavigation.replace,
    );
  });
}
