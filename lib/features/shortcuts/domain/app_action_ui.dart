/// What `AppActionDispatcher` needs from the screen, behind an interface so
/// the dispatcher is testable without a widget tree.
abstract class AppActionUi {
  /// Completes once the app can show a sheet or push a route (the home
  /// shell is on screen). Completes anyway after a generous timeout.
  Future<void> waitUntilReady();

  void showAddItemSheet();
  void showExpenseSheet();
  void showEventSheet();
  void openShopping(String listId);
  void openListsTab();

  /// A small confirmation after an item was added from a link.
  void toastItemAdded({required String item, required String list});
}
