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

  /// Pops to the home shell and opens the list [listId].
  void openList(String listId);

  /// Pops to the home shell and shows the Home tab.
  void openHomeTab();

  /// Pops to the home shell and shows the Money tab.
  void openFinanceTab();

  /// Pops to the home shell and shows the Calendar tab.
  void openCalendarTab();

  /// Pops to the home shell and opens the event [eventId].
  void openEvent(String eventId);

  /// Opens the weekly check-in over the Home shell.
  void openWeeklyCheckin();

  /// Opens the receipt archive (and optionally focuses [transactionId]).
  void openReceipts({String? transactionId});

  /// A small confirmation after an item was added from a link.
  void toastItemAdded({required String item, required String list});
}
