// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Twogether';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLists => 'Lists';

  @override
  String get tabFinance => 'Finance';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get emptyHomeTitle => 'Nothing here yet';

  @override
  String get emptyHomeBody => 'Connect with your partner to get started.';

  @override
  String get quickAddTitle => 'Add';

  @override
  String get quickAddExpense => 'Expense';

  @override
  String get quickAddExpenseHint => 'Amount, category, who paid';

  @override
  String get quickAddListItem => 'List item';

  @override
  String get quickAddListItemHint => 'Into any of your lists';

  @override
  String get quickAddEvent => 'Event';

  @override
  String get quickAddEventHint => 'Date, time, optional pin';

  @override
  String get emptyListsTitle => 'No lists yet';

  @override
  String get emptyListsBody =>
      'Create one and it shows up on your partner\'s phone too.';

  @override
  String get emptyListsAction => 'New list';

  @override
  String get emptyFinanceTitle => 'No expenses this month';

  @override
  String get emptyFinanceBody => 'Tap + to add one in three seconds.';

  @override
  String get emptyFinanceAction => 'Add expense';

  @override
  String get emptyCalendarTitle => 'Nothing planned';

  @override
  String get emptyCalendarBody => 'Add a date you both should remember.';

  @override
  String get emptyCalendarAction => 'New event';

  @override
  String get syncWaiting => 'Waiting to sync';

  @override
  String get syncError =>
      'Some changes could not be saved. We will keep trying.';
}
