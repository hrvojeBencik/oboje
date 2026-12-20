/// Something the app can be asked to do from outside its own UI: a home
/// screen quick action, an `oboje://` deep link or a Siri / App Shortcut.
/// All three entry points are turned into one of these and handed to
/// `AppActionDispatcher`, so they behave identically.
sealed class AppAction {
  const AppAction();
}

/// Add an item to a list. With [text] the item is added straight away (to
/// [listId], or to the most recently used list when that is `null`);
/// without it the quick-add sheet opens.
final class AddItemAction extends AppAction {
  const AddItemAction({this.text, this.listId});

  final String? text;
  final String? listId;

  @override
  bool operator ==(Object other) =>
      other is AddItemAction && other.text == text && other.listId == listId;

  @override
  int get hashCode => Object.hash(AddItemAction, text, listId);

  @override
  String toString() => 'AddItemAction(text: $text, listId: $listId)';
}

/// Open the add-expense sheet.
final class LogExpenseAction extends AppAction {
  const LogExpenseAction();

  @override
  bool operator ==(Object other) => other is LogExpenseAction;

  @override
  int get hashCode => (LogExpenseAction).hashCode;

  @override
  String toString() => 'LogExpenseAction()';
}

/// Open the add-event sheet.
final class AddEventAction extends AppAction {
  const AddEventAction();

  @override
  bool operator ==(Object other) => other is AddEventAction;

  @override
  int get hashCode => (AddEventAction).hashCode;

  @override
  String toString() => 'AddEventAction()';
}

/// Open shopping mode for [listId], or for the most recently used list
/// that still has unchecked items when it is `null`.
final class StartShoppingAction extends AppAction {
  const StartShoppingAction({this.listId});

  final String? listId;

  @override
  bool operator ==(Object other) =>
      other is StartShoppingAction && other.listId == listId;

  @override
  int get hashCode => Object.hash(StartShoppingAction, listId);

  @override
  String toString() => 'StartShoppingAction(listId: $listId)';
}

/// Open the list [listId] (from a push notification).
final class OpenListAction extends AppAction {
  const OpenListAction(this.listId);

  final String listId;

  @override
  bool operator ==(Object other) =>
      other is OpenListAction && other.listId == listId;

  @override
  int get hashCode => Object.hash(OpenListAction, listId);

  @override
  String toString() => 'OpenListAction($listId)';
}

/// Open the Money tab, from a push notification (`oboje://expenses`, or
/// `oboje://settle` from a 1.0 partner).
final class OpenFinanceAction extends AppAction {
  const OpenFinanceAction();

  @override
  bool operator ==(Object other) => other is OpenFinanceAction;

  @override
  int get hashCode => (OpenFinanceAction).hashCode;

  @override
  String toString() => 'OpenFinanceAction()';
}

/// Open the Home tab, from a thank-you push notification (`oboje://home`).
final class OpenHomeAction extends AppAction {
  const OpenHomeAction();

  @override
  bool operator ==(Object other) => other is OpenHomeAction;

  @override
  int get hashCode => (OpenHomeAction).hashCode;

  @override
  String toString() => 'OpenHomeAction()';
}

/// Open the event [eventId], or the Calendar tab when it is `null`, from a
/// push notification.
final class OpenCalendarAction extends AppAction {
  const OpenCalendarAction({this.eventId});

  final String? eventId;

  @override
  bool operator ==(Object other) =>
      other is OpenCalendarAction && other.eventId == eventId;

  @override
  int get hashCode => Object.hash(OpenCalendarAction, eventId);

  @override
  String toString() => 'OpenCalendarAction(eventId: $eventId)';
}

/// Opens the weekly check-in (`oboje://checkin`, the Sunday notification).
final class OpenCheckinAction extends AppAction {
  const OpenCheckinAction();

  @override
  bool operator ==(Object other) => other is OpenCheckinAction;

  @override
  int get hashCode => (OpenCheckinAction).hashCode;

  @override
  String toString() => 'OpenCheckinAction()';
}

/// Opens the receipt archive (`oboje://receipts`), optionally focusing
/// [transactionId] (from a warranty reminder notification).
final class OpenReceiptsAction extends AppAction {
  const OpenReceiptsAction({this.transactionId});

  final String? transactionId;

  @override
  bool operator ==(Object other) =>
      other is OpenReceiptsAction && other.transactionId == transactionId;

  @override
  int get hashCode => Object.hash(OpenReceiptsAction, transactionId);

  @override
  String toString() => 'OpenReceiptsAction(transactionId: $transactionId)';
}

/// The identifiers of the home screen quick actions (`ShortcutItem.type`).
abstract final class QuickActionType {
  static const String addItem = 'oboje.add_item';
  static const String logExpense = 'oboje.log_expense';
  static const String addEvent = 'oboje.add_event';
  static const String startShopping = 'oboje.start_shopping';

  /// The action behind a tapped quick action, or `null` for an unknown
  /// [type].
  static AppAction? toAction(String type) => switch (type) {
    addItem => const AddItemAction(),
    logExpense => const LogExpenseAction(),
    addEvent => const AddEventAction(),
    startShopping => const StartShoppingAction(),
    _ => null,
  };
}
