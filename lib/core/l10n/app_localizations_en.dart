// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Oboje';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLists => 'Lists';

  @override
  String get tabFinance => 'Money';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get emptyHomeTitle => 'You\'re all set';

  @override
  String get emptyHomeBody =>
      'Add a list, an expense or a date with the + button.';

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
  String get emptyListsBodySolo => 'Create one and start ticking things off.';

  @override
  String get emptyListsAction => 'New list';

  @override
  String get listsTitle => 'Lists';

  @override
  String get newList => 'New list';

  @override
  String get listName => 'List name';

  @override
  String get listTypeLabel => 'Type';

  @override
  String get listTypeSimple => 'Simple';

  @override
  String get listTypeSimpleHint => 'Quick checklist';

  @override
  String get listTypeComplex => 'Complex';

  @override
  String get listTypeComplexHint => 'Notes, photos, cost, due dates';

  @override
  String get templateStartFrom => 'Start from a template';

  @override
  String templateItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get templateGroceries => 'Weekly groceries';

  @override
  String get templateGroceriesItems =>
      'Milk|Bread|Eggs|Fruit|Vegetables|Coffee|Pasta|Cheese|Toilet paper';

  @override
  String get templateTrip => 'Trip packing';

  @override
  String get templateTripItems =>
      'Passports|Phone chargers|Toothbrushes|Medicines|Sunglasses|Swimwear|Travel adapter|Snacks for the road|Something to read';

  @override
  String get templateHosting => 'Hosting dinner';

  @override
  String get templateHostingItems =>
      'Plan the menu|Drinks|Snacks|Ice|Tidy the living room|Extra chairs|Playlist|Candles';

  @override
  String get templateGifts => 'Gift ideas';

  @override
  String get templateGiftsItems =>
      'A book they\'d love|Concert or theatre tickets|Something cosy to wear|A day out together|Something for the home|A handwritten card';

  @override
  String get templateMoving => 'Moving house';

  @override
  String get templateMovingItems =>
      'Book the movers|Boxes and tape|Label every box|Change your address|Move the internet|Read the meters|Clean the old place|Hand back the keys';

  @override
  String get templateCleaning => 'Spring cleaning';

  @override
  String get templateCleaningItems =>
      'Windows|Fridge|Oven|Wardrobes|Under the beds|Balcony|Curtains|Bathroom tiles';

  @override
  String get create => 'Create';

  @override
  String itemsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
      zero: 'All done',
    );
    return '$_temp0';
  }

  @override
  String itemsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String estimatedSuffix(String amount) {
    return '$amount est.';
  }

  @override
  String get listDeleted => 'List deleted';

  @override
  String get undo => 'Undo';

  @override
  String get addItem => 'Add item';

  @override
  String get doneSection => 'Done';

  @override
  String sharedWith(String name) {
    return 'shared with $name';
  }

  @override
  String get sharedWithPartner => 'shared with your partner';

  @override
  String get renameList => 'Rename list';

  @override
  String get deleteList => 'Delete list';

  @override
  String deleteListConfirm(String name) {
    return 'Delete \"$name\"? This can\'t be undone.';
  }

  @override
  String get itemDeleted => 'Item deleted';

  @override
  String get photos => 'Photos';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromLibrary => 'Choose from library';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String dueLabel(String date) {
    return 'due $date';
  }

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
  String get emptyCalendarBodySolo => 'Add a date you want to remember.';

  @override
  String get emptyCalendarAction => 'New event';

  @override
  String get syncWaiting => 'Waiting to sync';

  @override
  String get syncError =>
      'Some changes could not be saved. We will keep trying.';

  @override
  String get offlineBar => 'Offline · changes will sync later';

  @override
  String get welcomeTagline =>
      'Productivity for two. Lists, money and plans in one place.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get termsCaptionLead => 'By continuing you agree to the ';

  @override
  String get termsCaptionTerms => 'Terms';

  @override
  String get termsCaptionJoin => ' and ';

  @override
  String get termsCaptionPrivacy => 'Privacy Policy';

  @override
  String get termsCaptionEnd => '.';

  @override
  String get legalLinkFailed => 'Could not open the page. Please try again.';

  @override
  String get emailAuthTitle => 'Email';

  @override
  String get emailAuthSubtitle =>
      'Sign in, or create an account for the two of you.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get createAccount => 'Create account';

  @override
  String get emailHint => 'Email';

  @override
  String get passwordHint => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetEmailSent => 'Check your inbox.';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get continueLabel => 'Continue';

  @override
  String get profileSetupTitle => 'Set up your profile';

  @override
  String get profileSetupNameHint => 'Your name';

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profileNameRequired => 'Please enter your name';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get pairingTitle => 'Invite your partner';

  @override
  String get pairingInviteSubtitle =>
      'Share this code with your partner. Once they enter it, you both see everything here. It works for 24 hours.';

  @override
  String pairingExpiresCaption(String date) {
    return 'Expires $date';
  }

  @override
  String get pairingNewCode => 'Expired. Get a new code';

  @override
  String get pairingShareInvite => 'Share invite';

  @override
  String get pairingCopyCode => 'Copy code';

  @override
  String pairingInviteMessage(String appName, String code) {
    return 'Join me on $appName! Get the app here: https://oboje.app/get\nThen choose \"I have a code\" and enter $code.';
  }

  @override
  String get pairingCodeCopied => 'Code copied';

  @override
  String get pairingHaveCode => 'I have a code';

  @override
  String get pairingShowMyCode => 'Show my code';

  @override
  String get pairingContinueSolo => 'Continue on my own';

  @override
  String get pairingCurrencyPickerTitle => 'Choose currency';

  @override
  String get currencyPickerSearchHint => 'Search by code, name or symbol';

  @override
  String get currencyPickerCommon => 'Common';

  @override
  String get currencyPickerAll => 'All currencies';

  @override
  String get currencyPickerNoResults => 'No currency found';

  @override
  String get pairingEnterSubtitle =>
      'Enter the 6-character code your partner shared.';

  @override
  String get pairingConnect => 'Connect';

  @override
  String get pairingInvalidCode => 'That code is not valid';

  @override
  String get pairingExpired => 'That code has expired';

  @override
  String get pairingOwnCode => 'That is your own code';

  @override
  String get pairingAlreadyPaired => 'You are already connected';

  @override
  String get pairingCurrencyMismatch =>
      'Your space and theirs use different currencies, so your money can’t move over. You can start fresh instead.';

  @override
  String get pairingSyncIncomplete =>
      'Your changes could not be sent yet. Check your connection and try again.';

  @override
  String get pairingUnknownError => 'Something went wrong. Try again.';

  @override
  String get guestStart => 'Start without an account';

  @override
  String get guestOrSignIn => 'or sign in';

  @override
  String get guestAccountTitle => 'Create your account';

  @override
  String get guestAccountBodyInvite =>
      'You need an account to invite someone. Your lists, money and dates come with you.';

  @override
  String get guestAccountBodyPlus =>
      'You need an account for Oboje Plus. Your lists, money and dates come with you.';

  @override
  String get guestAccountBodySettings =>
      'Your lists, money and dates come with you, and stay safe if you lose this phone.';

  @override
  String get guestDataTitle => 'Add what you entered on this phone?';

  @override
  String get guestDataBody =>
      'This account already has a space. We can add your lists, money and dates to it. Everyone in the space will see them.';

  @override
  String guestDataMoneyStays(String currency) {
    return 'Your expenses and income can\'t be added, because that space uses $currency. They will be deleted.';
  }

  @override
  String get guestDataBring => 'Add them';

  @override
  String get guestDataLeave => 'Delete them';

  @override
  String get guestDataLeaveConfirmBody =>
      'What you entered on this phone before signing in will be deleted. This can\'t be undone.';

  @override
  String get settingsGuestTitle => 'No account yet';

  @override
  String get settingsGuestHint =>
      'Everything is only on this phone. Create an account to keep it safe and share it.';

  @override
  String get settingsGuestAccount => 'Create account or sign in';

  @override
  String get settingsGuestErase => 'Delete everything on this phone';

  @override
  String get settingsGuestEraseTitle => 'Delete everything?';

  @override
  String get settingsGuestEraseBody =>
      'Your lists, money and dates will be deleted from this phone. There is no copy anywhere else.';

  @override
  String get settingsGuestEraseConfirm => 'Delete';

  @override
  String get bringDataTitle =>
      'Bring your lists, money and dates into the shared space?';

  @override
  String get bringDataBody =>
      'Everything you added on your own moves over, and you both see it. Or start fresh: your own lists, money and dates are kept aside and come back if you ever disconnect.';

  @override
  String get bringDataBring => 'Bring it over';

  @override
  String get bringDataFresh => 'Start fresh';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfileSection => 'PROFILE';

  @override
  String get settingsPartnerSection => 'PARTNER';

  @override
  String get settingsInvitePartner => 'Invite your partner';

  @override
  String get settingsInvitePartnerHint => 'Share a code to plan together';

  @override
  String get settingsPartnershipSection => 'PARTNERSHIP';

  @override
  String get settingsSpaceSection => 'YOUR SPACE';

  @override
  String get settingsAccountSection => 'ACCOUNT';

  @override
  String get settingsAppearanceSection => 'APPEARANCE';

  @override
  String get settingsLegalSection => 'LEGAL';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsAnalytics => 'Share anonymous usage data';

  @override
  String get settingsAnalyticsHint =>
      'Helps us see which features people use. No ads, nothing you write, no device IDs.';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsHaptics => 'Haptics';

  @override
  String get settingsPhoneCalendars => 'Phone calendars';

  @override
  String get settingsPhoneCalendarsHint =>
      'Show events from your phone\'s calendars next to your shared ones. They stay on this phone and are never shared.';

  @override
  String get settingsPhoneCalendarsDenied =>
      'Oboje can\'t see your calendars. You can allow it in your phone\'s settings whenever you like.';

  @override
  String get settingsPhoneCalendarsOpenSettings => 'Open settings';

  @override
  String get settingsPhoneCalendarsPick => 'Calendars to show';

  @override
  String get settingsPhoneCalendarsNone => 'No calendars found on this phone.';

  @override
  String get phoneExport => 'Add Oboje events to my calendar';

  @override
  String get phoneExportHint =>
      'Your events show up in your phone\'s calendar and stay in step both ways.';

  @override
  String get phoneExportExplainerTitle => 'Your Oboje events, in your calendar';

  @override
  String get phoneExportExplainerShared =>
      'Oboje adds your shared events, and your own “just me” ones, to a calendar on this phone. Your partner\'s “just me” events stay private.';

  @override
  String get phoneExportExplainerBothWays =>
      'Change the title, time or place there and Oboje updates it for both of you. Delete one there and it\'s deleted in Oboje too, with a moment to undo.';

  @override
  String get phoneExportExplainerOff =>
      'Turn it off any time and Oboje takes its events out of your calendar again.';

  @override
  String get phoneExportContinue => 'Continue';

  @override
  String get phoneExportPickTitle => 'Choose a calendar';

  @override
  String get phoneExportNewCalendar => 'New calendar “Oboje”';

  @override
  String get phoneExportNewCalendarHint => 'Keeps Oboje\'s events together';

  @override
  String get phoneExportNewCalendarLocal => 'Only on this phone';

  @override
  String get phoneExportUseCalendar => 'Use this calendar';

  @override
  String get phoneExportCreateFailed =>
      'This phone couldn\'t make a new calendar. Pick one of yours instead.';

  @override
  String get phoneExportUnavailable =>
      'That calendar can\'t take new events. Pick another one.';

  @override
  String get phoneExportAccountLocal => 'On this phone';

  @override
  String get phoneExportAccountOther => 'Other';

  @override
  String phoneExportStatus(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return 'Calendar: $name · $_temp0';
  }

  @override
  String phoneExportSynced(String time) {
    return 'synced $time';
  }

  @override
  String get phoneExportSyncing => 'Syncing…';

  @override
  String get phoneExportSyncNow => 'Sync now';

  @override
  String get phoneExportChangeHint => 'Choose another calendar';

  @override
  String get phoneExportPausedMassDelete =>
      'Paused: many Oboje events disappeared from your calendar at once. Nothing was deleted in Oboje.';

  @override
  String get phoneExportPausedCalendarMissing =>
      'Paused: the calendar Oboje used is gone. Choose another one to carry on.';

  @override
  String get phoneExportPausedPermission =>
      'Paused: Oboje can no longer reach your calendar.';

  @override
  String get phoneExportResume => 'Add them back';

  @override
  String get phoneExportChooseCalendar => 'Choose a calendar';

  @override
  String get phoneExportAllowAccess => 'Allow access';

  @override
  String get phoneExportPlusLapsed =>
      'Waiting for Plus. Your events stay in your calendar as they are.';

  @override
  String get phoneExportNeedsAccess =>
      'Oboje needs full access to your calendars to add events. You can allow it in your phone\'s settings.';

  @override
  String get phoneExportRemoved =>
      'Oboje\'s events were taken out of your calendar.';

  @override
  String phoneExportDeletedInPhone(String title) {
    return '“$title” was deleted in your phone calendar';
  }

  @override
  String get phoneExportBannerTitle => 'Calendar sync paused';

  @override
  String get phoneExportBannerReview => 'Review';

  @override
  String get fromYourPhone => 'From your phone';

  @override
  String get deviceEventOpen => 'Open in Calendar';

  @override
  String get deviceEventNoTitle => '(No title)';

  @override
  String get deviceEventReadOnlyNote =>
      'Only you can see this. Edit it in your Calendar app.';

  @override
  String get settingsDisconnect => 'Disconnect';

  @override
  String settingsDisconnectConfirmTitle(String name) {
    return 'Disconnect from $name?';
  }

  @override
  String get settingsDisconnectConfirmBody =>
      'Your shared lists, expenses and events stay behind and won’t be shown to either of you any more. You’ll each go back to your own space.';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String settingsConnectedSince(String date) {
    return 'Connected since $date';
  }

  @override
  String get settingsCurrencyLabel => 'Currency';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutUnsyncedTitle => 'Sign out with unsynced changes?';

  @override
  String settingsSignOutUnsyncedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes have not been synced and will be lost if you sign out.',
      one: '1 change has not been synced and will be lost if you sign out.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSignOutAnyway => 'Sign out anyway';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountTitle => 'Delete your account?';

  @override
  String settingsDeleteAccountBody(String appName) {
    return 'This permanently deletes your $appName account and your profile, and signs you out of every device. It cannot be undone.\n\nYour partner keeps the space you shared, with all your lists, money and dates, as their own. What you did only for yourself is erased.\n\nChanges that have not synced yet may be lost.';
  }

  @override
  String settingsDeleteAccountBodySolo(String appName) {
    return 'This permanently deletes your $appName account and your profile, and signs you out of every device. It cannot be undone.\n\nYour lists, expenses, events and attachments are erased within 30 days.\n\nChanges that have not synced yet may be lost.';
  }

  @override
  String settingsDeleteAccountTypeHint(String phrase) {
    return 'Type $phrase to confirm';
  }

  @override
  String get settingsDeleteAccountPhrase => 'DELETE';

  @override
  String get settingsDeleteAccountConfirm => 'Delete my account';

  @override
  String get settingsDeleteAccountOffline =>
      'You are offline. Connect to the internet to delete your account. Nothing was deleted.';

  @override
  String get settingsDeleteAccountFailed =>
      'We could not delete your account. Nothing was deleted. Please try again.';

  @override
  String settingsVersion(String version) {
    return 'Oboje $version';
  }

  @override
  String get description => 'Description';

  @override
  String get descriptionHint => 'Add notes, size, color…';

  @override
  String get link => 'Link';

  @override
  String get linkHint => 'Paste a link';

  @override
  String get copied => 'Copied';

  @override
  String get dueDate => 'Due date';

  @override
  String get noDueDate => 'No due date';

  @override
  String get estimatedCost => 'Estimated cost';

  @override
  String get assignedTo => 'Assigned to';

  @override
  String get assigneeMe => 'You';

  @override
  String get assigneePartner => 'Partner';

  @override
  String get formerPartner => 'Former partner';

  @override
  String get assigneeNobody => 'Nobody';

  @override
  String get markPurchased => 'Mark as purchased';

  @override
  String get purchased => 'Purchased';

  @override
  String get undoPurchase => 'Undo';

  @override
  String get purchasedSnack => 'Added to your purchases';

  @override
  String get addExpense => 'Add expense';

  @override
  String get save => 'Save';

  @override
  String get quickAddItemTitle => 'Add item';

  @override
  String get add => 'Add';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get createListFirst => 'Create a list first';

  @override
  String itemAddedTo(String list) {
    return 'Added to $list';
  }

  @override
  String get addTransactionTitle => 'Add transaction';

  @override
  String get addIncome => 'Add income';

  @override
  String get addToFund => 'Add to fund';

  @override
  String get withdrawFromFund => 'Withdraw';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get closeLabel => 'Close';

  @override
  String get deleteTransactionAction => 'Delete transaction';

  @override
  String get deleteTransactionConfirmTitle => 'Delete this transaction?';

  @override
  String get deleteTransactionConfirmBody =>
      'It will be removed for both of you.';

  @override
  String get discardExpenseTitle => 'Discard this expense?';

  @override
  String get discardEntryTitle => 'Discard this entry?';

  @override
  String get discardEventTitle => 'Discard this event?';

  @override
  String get discardEntryBody => 'What you entered will be lost.';

  @override
  String get discardAction => 'Discard';

  @override
  String get keepEditingAction => 'Keep editing';

  @override
  String get numpadDecimal => 'Decimal separator';

  @override
  String get titleFieldHint => 'What for?';

  @override
  String chipPaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get chipPaidByYou => 'Paid by you';

  @override
  String get paidByYou => 'paid by you';

  @override
  String get chipDateYesterday => 'Yesterday';

  @override
  String get chipDatePick => 'Pick a date';

  @override
  String get chipDone => 'Done';

  @override
  String get chipPaidByTitle => 'Paid by';

  @override
  String get chipDateTitle => 'Date';

  @override
  String get chipCategoryTitle => 'Category';

  @override
  String get chipFundTitle => 'Fund';

  @override
  String amountSemanticsEmpty(String currency) {
    return 'Amount, zero $currency';
  }

  @override
  String amountSemanticsWhole(int whole, String currency) {
    return 'Amount, $whole $currency';
  }

  @override
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  ) {
    return 'Amount, $whole $currency and $fraction $unit';
  }

  @override
  String get fractionUnitCents => 'cents';

  @override
  String get fractionUnitThousandths => 'thousandths';

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeIncome => 'Income';

  @override
  String get typeFund => 'Fund';

  @override
  String get payerMe => 'You';

  @override
  String get payerShared => 'Shared';

  @override
  String get today => 'Today';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'Add a note';

  @override
  String get receipt => 'Receipt';

  @override
  String get addReceipt => 'Add receipt';

  @override
  String get hasReceipt => 'Has a receipt';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get chooseFund => 'Choose a fund';

  @override
  String get transactionSaved => 'Transaction saved';

  @override
  String get editTransactionTitle => 'Edit transaction';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get financeTitle => 'Money';

  @override
  String monthSpend(String month) {
    return '$month SPEND';
  }

  @override
  String get segmentTransactions => 'Transactions';

  @override
  String get segmentFunds => 'Funds';

  @override
  String get filterAll => 'All';

  @override
  String get todayLabel => 'TODAY';

  @override
  String get yesterdayLabel => 'YESTERDAY';

  @override
  String paidBy(String name) {
    return 'paid by $name';
  }

  @override
  String get newFund => 'New fund';

  @override
  String get editFund => 'Edit fund';

  @override
  String get deleteFund => 'Delete fund';

  @override
  String get fundNotEmpty =>
      'Withdraw the balance to zero before deleting this fund.';

  @override
  String get fundInUse => 'This fund is used by a recurring rule';

  @override
  String get insufficientFunds => 'Not enough in this fund.';

  @override
  String availableBalance(String amount) {
    return 'Available: $amount';
  }

  @override
  String get fundName => 'Fund name';

  @override
  String get fundTarget => 'Target amount';

  @override
  String get fundDeadlineLabel => 'Deadline';

  @override
  String get fundGoalTitle => 'Goal';

  @override
  String get fundGoalOptional => 'Optional';

  @override
  String get fundIconTitle => 'Icon';

  @override
  String get fundByTitle => 'By';

  @override
  String get fundClear => 'Clear';

  @override
  String fundSaveMonthly(String amount, String month) {
    return 'Save $amount a month to reach it by $month';
  }

  @override
  String get fundDatePassed => 'The target date has passed';

  @override
  String fundDeadline(String date) {
    return 'by $date';
  }

  @override
  String fundOf(String current, String target) {
    return '$current of $target';
  }

  @override
  String get goalReached => 'Goal reached';

  @override
  String toGo(String amount) {
    return '$amount to go';
  }

  @override
  String get fundBalanceLabel => 'BALANCE';

  @override
  String get deposit => 'Deposit';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get history => 'History';

  @override
  String get emptyFundsTitle => 'No funds yet';

  @override
  String get emptyFundsBody =>
      'Create one to start saving toward something together.';

  @override
  String get emptyFundsBodySolo =>
      'Create one to start saving toward something.';

  @override
  String get recurringTitle => 'Recurring';

  @override
  String get newRecurring => 'New recurring';

  @override
  String get editRecurring => 'Edit recurring';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyYearly => 'Yearly';

  @override
  String nextRun(String date) {
    return 'next $date';
  }

  @override
  String get firstRun => 'First run';

  @override
  String get ruleDeleted => 'Rule deleted';

  @override
  String get emptyRecurringTitle => 'No recurring rules yet';

  @override
  String get emptyRecurringBody =>
      'Set one up for the bills and transfers that repeat every week, month or year.';

  @override
  String get recurringSubscription => 'Subscription';

  @override
  String get recurringSubscriptionHint => 'Streaming, apps, memberships';

  @override
  String get recurringSectionSubscriptions => 'Subscriptions';

  @override
  String get recurringSectionBills => 'Bills';

  @override
  String get recurringSectionIncome => 'Income and savings';

  @override
  String get recurringEveryMonth => 'Goes out every month';

  @override
  String recurringPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String recurringPerYear(String amount) {
    return '$amount a year';
  }

  @override
  String recurringSubscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0';
  }

  @override
  String get recurringDueToday => 'today';

  @override
  String get recurringDueTomorrow => 'tomorrow';

  @override
  String recurringDueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get recurringPaused => 'Paused';

  @override
  String recurringEntryActive(int count) {
    return '$count active';
  }

  @override
  String get recurringEntryEmpty => 'Add rent, subscriptions…';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryName => 'Category name';

  @override
  String get newCategory => 'New category';

  @override
  String get renameCategory => 'Rename category';

  @override
  String get categoryInUse =>
      'This category is used by a transaction and can\'t be deleted.';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get kindExpense => 'Expense';

  @override
  String get kindIncome => 'Income';

  @override
  String get cancel => 'Cancel';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get todayGroup => 'TODAY';

  @override
  String get thisWeekGroup => 'THIS WEEK';

  @override
  String get laterGroup => 'LATER';

  @override
  String get earlier => 'Earlier';

  @override
  String get allDay => 'All day';

  @override
  String get newEvent => 'New event';

  @override
  String get editEvent => 'Edit event';

  @override
  String get eventTitleHint => 'Event title';

  @override
  String get location => 'Location';

  @override
  String get locationHint => 'Location';

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderNone => 'None';

  @override
  String get reminder15m => '15 min';

  @override
  String get reminder1h => '1 hour';

  @override
  String get reminder1d => '1 day';

  @override
  String get reminder1w => '1 week';

  @override
  String get noReminder => 'No reminder';

  @override
  String remindBefore(String label) {
    return 'Remind $label before';
  }

  @override
  String reminderBody(String label, String time) {
    return 'in $label · $time';
  }

  @override
  String get pinCountdown => 'Pin countdown on Home';

  @override
  String get showCountdownOnHome => 'Show countdown on Home';

  @override
  String get deleteEvent => 'Delete event';

  @override
  String deleteEventConfirm(String title) {
    return 'Delete \"$title\"? This can\'t be undone.';
  }

  @override
  String get eventDeleted => 'Event deleted';

  @override
  String deleteRepeatingEventConfirm(String title) {
    return 'Delete \"$title\" and all of its repeats? There are no single-occurrence exceptions yet, so the whole series goes. This can\'t be undone.';
  }

  @override
  String get eventEnds => 'Ends';

  @override
  String get eventEndDate => 'End date';

  @override
  String get eventEndTime => 'End time';

  @override
  String get eventEndError => 'The end must be after the start.';

  @override
  String get repeat => 'Repeat';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatEveryTwoWeeks => 'Every 2 weeks';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get repeatUntil => 'Until';

  @override
  String get repeatUntilDate => 'Until date';

  @override
  String get repeatUntilError =>
      'The until date is before the first occurrence.';

  @override
  String get repeatSeriesNote => 'Changes apply to the whole series.';

  @override
  String repeatsUntil(String rule, String date) {
    return '$rule until $date';
  }

  @override
  String get eventWhatsHappening => 'What\'s happening?';

  @override
  String get addEvent => 'Add event';

  @override
  String get eventChipDate => 'Date';

  @override
  String get eventChipTime => 'Time';

  @override
  String get eventChipMore => 'More';

  @override
  String get eventMoreTitle => 'More';

  @override
  String get eventPinned => 'Pinned';

  @override
  String get eventAudienceTogether => 'Together';

  @override
  String get eventAudienceJustMe => 'Just me';

  @override
  String get eventPersonalYou => 'Just you';

  @override
  String eventPersonalPartner(String name) {
    return 'Just $name';
  }

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get thisWeekend => 'This weekend';

  @override
  String get nextWeek => 'Next week';

  @override
  String get eventStarts => 'Starts';

  @override
  String get eventLastDay => 'Last day';

  @override
  String get durationHalfHour => '30 min';

  @override
  String get durationOneHour => '1 hour';

  @override
  String get durationTwoHours => '2 hours';

  @override
  String get durationEvening => 'All evening';

  @override
  String get durationNoEnd => 'No end';

  @override
  String get repeatEveryDay => 'Every day';

  @override
  String get repeatEveryWeek => 'Every week';

  @override
  String get repeatEveryTwoWeeksPhrase => 'Every 2 weeks';

  @override
  String get repeatEveryMonth => 'Every month';

  @override
  String get repeatEveryYear => 'Every year';

  @override
  String eventSummaryRepeat(String rule, String when) {
    return '$rule · from $when';
  }

  @override
  String eventSummaryUntil(String summary, String date) {
    return '$summary · until $date';
  }

  @override
  String eventSummaryJoin(String day, String time) {
    return '$day · $time';
  }

  @override
  String eventSummaryRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String eventWhenSemantics(String summary) {
    return 'When: $summary. Tap to change the date.';
  }

  @override
  String reminderChipValue(String label) {
    return '$label before';
  }

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarNothingThisDay => 'Nothing planned this day';

  @override
  String calendarDayLabel(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
      zero: 'no events',
    );
    return '$date, $_temp0';
  }

  @override
  String calendarDayHeader(String date, int count) {
    return '$date · $count';
  }

  @override
  String pinnedDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '$days day',
      zero: 'Today',
    );
    return 'PINNED · $_temp0';
  }

  @override
  String get seeAll => 'See all';

  @override
  String get homeActiveLists => 'Active lists';

  @override
  String get homeUpcoming => 'Upcoming';

  @override
  String get homeRecentActivity => 'Recent activity';

  @override
  String homeSpentTogether(String month) {
    return 'Spent together in $month';
  }

  @override
  String homeSpent(String month) {
    return 'Spent in $month';
  }

  @override
  String get homeInviteTitle => 'Made for two';

  @override
  String get homeInviteBody =>
      'Invite your partner and share everything you have added here.';

  @override
  String get homeInviteAction => 'Invite';

  @override
  String get homeInviteDismiss => 'Dismiss';

  @override
  String homeExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String activityAddedItem(String name, String item, String list) {
    return '$name added $item to $list';
  }

  @override
  String activityAddedItems(String name, int count, String list) {
    return '$name added $count items to $list';
  }

  @override
  String activityCheckedItem(String name, String item, String list) {
    return '$name ticked $item in $list';
  }

  @override
  String activityCheckedItems(String name, int count, String list) {
    return '$name ticked $count items in $list';
  }

  @override
  String checkedByCaption(String name) {
    return 'by $name';
  }

  @override
  String activityLoggedExpense(String name, String amount) {
    return '$name logged $amount';
  }

  @override
  String activityLoggedExpenseIn(String name, String amount, String category) {
    return '$name logged $amount · $category';
  }

  @override
  String activityAddedEvent(String name, String title, String date) {
    return '$name added $title on $date';
  }

  @override
  String partnerActive(String name, String ago) {
    return '$name active $ago';
  }

  @override
  String partnerJoined(String name) {
    return '$name joined';
  }

  @override
  String get partnerJoinedGeneric => 'Your partner joined';

  @override
  String partnerDeletedAccount(String name) {
    return '$name deleted their account. Your lists, money and dates are still here.';
  }

  @override
  String get partnerDeletedAccountGeneric =>
      'Your partner deleted their account. Your lists, money and dates are still here.';

  @override
  String get pinHintTitle => 'Pin an event';

  @override
  String get pinHintBody =>
      'Pin a date on Calendar and it shows up here as a countdown.';

  @override
  String get openCalendar => 'Open Calendar';

  @override
  String get relativeJustNow => 'just now';

  @override
  String relativeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get relativeYesterday => 'yesterday';

  @override
  String relativeDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get splashOffline => 'Can\'t reach the server. Retrying…';

  @override
  String get splashRetry => 'Retry';

  @override
  String countdownDaysShort(int days) {
    return '$days d';
  }

  @override
  String get countdownTomorrow => 'Tomorrow';

  @override
  String get pinnedLabel => 'Pinned';

  @override
  String get syncDone => 'Synced';

  @override
  String get budget => 'Budget';

  @override
  String get budgetOptional => 'Budget (optional)';

  @override
  String get budgetNone => 'No budget';

  @override
  String get budgetSet => 'Set budget';

  @override
  String get budgetEdit => 'Edit budget';

  @override
  String get budgetRemove => 'Remove budget';

  @override
  String get budgetSpentSoFar => 'Spent so far';

  @override
  String budgetOf(String spent, String budget) {
    return '$spent of $budget';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount left';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount over budget';
  }

  @override
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  ) {
    return 'Budget $budget. $spent spent, $planned planned. $status';
  }

  @override
  String get delete => 'Delete';

  @override
  String get doneAction => 'Done';

  @override
  String get swipeDeleteHint => 'Swipe left to delete';

  @override
  String get deleteItemConfirmTitle => 'Delete this item?';

  @override
  String get deleteItemConfirmBody => 'It will be removed for both of you.';

  @override
  String get deleteConfirmBodySolo => 'It will be removed.';

  @override
  String get itemSaved => 'Saved';

  @override
  String get itemTitleHint => 'Item';

  @override
  String get itemNotesHint => 'Add notes';

  @override
  String get chipPrice => 'Price';

  @override
  String get chipPriceRemove => 'Remove price';

  @override
  String get chipAssignee => 'Assignee';

  @override
  String get chipLink => 'Link';

  @override
  String get dueTomorrow => 'Tomorrow';

  @override
  String get dueThisWeekend => 'This weekend';

  @override
  String get dueNextWeek => 'Next week';

  @override
  String get dueCalendar => 'Pick a date';

  @override
  String get dueDateTitle => 'Due date';

  @override
  String get assigneeTitle => 'Assigned to';

  @override
  String get linkTitle => 'Link';

  @override
  String get settingsLanguageSection => 'LANGUAGE';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get onboardingTitle => 'Let\'s set up your space';

  @override
  String get onboardingShoppingList => 'Start a shopping list';

  @override
  String get onboardingExpense => 'Log a shared expense';

  @override
  String get onboardingExpenseSolo => 'Log an expense';

  @override
  String get onboardingEvent => 'Add a date to remember';

  @override
  String get onboardingSkip => 'Skip for now';

  @override
  String get onboardingShoppingListName => 'Shopping';

  @override
  String settingsCurrencyChangeTitle(String code) {
    return 'Change currency to $code?';
  }

  @override
  String settingsCurrencyChangeBody(String name) {
    return 'Both of you will see amounts in $name. Existing amounts are not converted.';
  }

  @override
  String settingsCurrencyChangeBodySolo(String name) {
    return 'Amounts will show in $name. Existing amounts are not converted.';
  }

  @override
  String get settingsCurrencyChangeConfirm => 'Change';

  @override
  String get settingsCurrencyOffline =>
      'You are offline. Connect to the internet to change the currency.';

  @override
  String get oftenAdded => 'Often added';

  @override
  String get startShopping => 'Start shopping';

  @override
  String shoppingProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get shoppingInCart => 'In the cart';

  @override
  String get shoppingAllDone => 'All done';

  @override
  String get shoppingAllDoneBody => 'Everything is in the cart.';

  @override
  String get shoppingFinish => 'Finish';

  @override
  String get logAsExpense => 'Log as expense';

  @override
  String listExpenseNote(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$name · $_temp0';
  }

  @override
  String get expenseLogged => 'Expense logged';

  @override
  String get clearTickedItems => 'Clear ticked items';

  @override
  String itemsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items removed',
      one: '1 item removed',
    );
    return '$_temp0';
  }

  @override
  String get shoppingEmpty => 'Nothing left to buy';

  @override
  String get overviewEntryTitle => 'Spending overview';

  @override
  String get overviewEntrySubtitle => 'By category and who paid';

  @override
  String get overviewTitle => 'Spending';

  @override
  String get overviewTotalCaption => 'TOTAL SPENT';

  @override
  String get overviewFirstMonth => 'First month';

  @override
  String overviewLess(String amount, String month) {
    return '$amount less than $month';
  }

  @override
  String overviewMore(String amount, String month) {
    return '$amount more than $month';
  }

  @override
  String overviewSame(String month) {
    return 'Same as $month';
  }

  @override
  String get overviewByCategory => 'By category';

  @override
  String get overviewUncategorized => 'No category';

  @override
  String get overviewWhoPaid => 'Who paid';

  @override
  String overviewYouPaid(String amount) {
    return 'You paid $amount';
  }

  @override
  String overviewPartnerPaid(String name, String amount) {
    return '$name paid $amount';
  }

  @override
  String overviewSharedPaid(String amount) {
    return 'Shared $amount';
  }

  @override
  String get overviewDaily => 'Daily rhythm';

  @override
  String overviewEmptyTitle(String month) {
    return 'No spending in $month';
  }

  @override
  String get overviewEmptyBody => 'Add an expense and it shows up here.';

  @override
  String get overviewPrevMonth => 'Previous month';

  @override
  String get overviewNextMonth => 'Next month';

  @override
  String overviewCategorySemantics(String name, int percent) {
    return '$name $percent percent';
  }

  @override
  String overviewChartSemantics(String summary) {
    return 'Spending by category: $summary';
  }

  @override
  String overviewDailySemantics(int day) {
    return 'Daily spending, highest on day $day';
  }

  @override
  String get shortcutAddToList => 'Add to list';

  @override
  String get shortcutLogExpense => 'Log expense';

  @override
  String get shortcutAddEvent => 'Add event';

  @override
  String get shortcutStartShopping => 'Start shopping';

  @override
  String deepLinkItemAdded(String item, String list) {
    return 'Added $item to $list';
  }

  @override
  String get widgetWhenToday => 'Today';

  @override
  String get widgetWhenTomorrow => 'Tomorrow';

  @override
  String widgetWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'In $count day',
    );
    return '$_temp0';
  }

  @override
  String get widgetNoUpcoming => 'No upcoming dates';

  @override
  String get widgetNoUpcomingHint => 'Plan something together.';

  @override
  String get widgetNoUpcomingHintSolo => 'Add a date to see it here.';

  @override
  String get widgetNotPaired => 'Not paired yet';

  @override
  String get widgetNoLists => 'No lists yet';

  @override
  String get widgetListDone => 'Nothing left to get';

  @override
  String widgetMore(int count) {
    return '+$count more';
  }

  @override
  String pushPrimerTitle(String name) {
    return 'Get a nudge when $name adds something?';
  }

  @override
  String get pushPrimerTitleNoName =>
      'Get a nudge when your partner adds something?';

  @override
  String get pushPrimerBody =>
      'We\'ll tell you about shared lists, expenses and plans. You pick what, and you can set quiet hours.';

  @override
  String get pushPrimerAccept => 'Turn on';

  @override
  String get pushPrimerDecline => 'Not now';

  @override
  String get pushToastOpen => 'Open';

  @override
  String get settingsNotificationsSection => 'NOTIFICATIONS';

  @override
  String get notifEnabled => 'Notifications';

  @override
  String get notifLists => 'List changes';

  @override
  String get notifExpenses => 'Expenses';

  @override
  String get notifCalendar => 'Calendar';

  @override
  String get notifQuietHours => 'Quiet hours';

  @override
  String get notifQuietFrom => 'From';

  @override
  String get notifQuietTo => 'To';

  @override
  String get notifQuietHint => 'No notifications between these times.';

  @override
  String get notifSystemOff =>
      'Notifications are off for Oboje in your phone\'s settings. You can allow them there whenever you like.';

  @override
  String get plusHeroSubtitle => 'for both of you';

  @override
  String get plusHeroSubtitleSolo => 'for you, and your partner when they join';

  @override
  String get plusBadge => 'Plus';

  @override
  String get plusBenefitsTitle => 'What you get';

  @override
  String get plusBenefitPhotos => 'Photos on items and receipts';

  @override
  String get plusBenefitBudgets => 'List and category budgets';

  @override
  String get plusBenefitOverview => 'Spending overview, trends and CSV export';

  @override
  String get plusBenefitGoals => 'More than one savings goal';

  @override
  String get plusBenefitWidgets => 'Home-screen widgets';

  @override
  String get plusBenefitPhoneCalendars =>
      'Two-way sync with your phone\'s calendar';

  @override
  String get plusBenefitAppIcons => 'Alternative app icons';

  @override
  String get plusPlanYearly => 'Yearly';

  @override
  String get plusPlanMonthly => 'Monthly';

  @override
  String get plusSavePercent => 'Save 37%';

  @override
  String plusPricePerYear(String price) {
    return '$price/year';
  }

  @override
  String plusPricePerMonth(String price) {
    return '$price/month';
  }

  @override
  String get plusPlaceholderYearlyPrice => '€29.99';

  @override
  String get plusPlaceholderMonthlyPrice => '€3.99';

  @override
  String get plusStartTrial => 'Start 7-day free trial';

  @override
  String get plusComingSoon => 'Coming soon';

  @override
  String get plusRestore => 'Restore purchases';

  @override
  String get plusSmallPrint =>
      'The subscription renews automatically until you cancel it. You can cancel any time in the App Store or Google Play settings.';

  @override
  String get plusTerms => 'Terms';

  @override
  String get plusPrivacy => 'Privacy';

  @override
  String get plusReassurance => 'One subscription covers both partners';

  @override
  String get plusReassuranceSolo =>
      'When your partner joins, Plus covers them too';

  @override
  String get plusNoticeUnavailable => 'Purchases are not available yet.';

  @override
  String get plusNoticeRestored => 'Purchases restored.';

  @override
  String get plusNoticeNothingToRestore => 'Nothing to restore.';

  @override
  String get plusNoticeFailed => 'Something went wrong. Please try again.';

  @override
  String get plusSubscribe => 'Subscribe';

  @override
  String get plusNoticeNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get plusNoticeNotAllowed =>
      'Purchases are not allowed on this device or account.';

  @override
  String get plusNoticePending => 'Your purchase is waiting for approval.';

  @override
  String plusSettingsActiveUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get plusSettingsFree => 'Free';

  @override
  String get plusGoalLockedHint =>
      'A second savings goal is part of Oboje Plus';

  @override
  String get widgetLocked => 'Unlock with Oboje Plus';

  @override
  String get monthlyBudgetTitle => 'This month\'s budget';

  @override
  String get monthlyBudgetEmptyPrompt => 'Set a monthly limit';

  @override
  String get monthlyBudgetSheetTitle => 'Monthly limit';

  @override
  String get monthlyBudgetRemove => 'Remove limit';

  @override
  String monthlyBudgetOfLimit(String limit) {
    return 'of $limit';
  }

  @override
  String monthlyBudgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String monthlyBudgetOver(String amount) {
    return '$amount over';
  }

  @override
  String monthlyBudgetDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String monthlyBudgetPerDay(String amount) {
    return '≈ $amount a day';
  }

  @override
  String monthlyBudgetLeftThisMonth(String amount) {
    return '$amount left this month';
  }

  @override
  String monthlyBudgetLeftAfterThis(String amount) {
    return '$amount left after this';
  }

  @override
  String monthlyBudgetOverTheLimit(String amount) {
    return '$amount over the limit';
  }

  @override
  String get monthlyBudgetOffline =>
      'You are offline. Connect to the internet to update the monthly limit.';

  @override
  String monthlyBudgetSemantics(String spent, String limit, String status) {
    return 'This month\'s budget: $spent spent of $limit, $status';
  }

  @override
  String get settingsAboutSection => 'ABOUT';

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String whatsNewSheetTitle(String version) {
    return 'What\'s new in $version';
  }

  @override
  String get whatsNewGotIt => 'Got it';

  @override
  String whatsNewVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get whatsNew110CalendarSyncTitle => 'Sync with your phone\'s calendar';

  @override
  String get whatsNew110CalendarSyncBody =>
      'Shared events go to the calendar you pick, and changes you make there come back to Oboje.';

  @override
  String get whatsNew110MoneyToolsTitle => 'Smarter money';

  @override
  String get whatsNew110MoneyToolsBody =>
      'Budgets per category with alerts at 80% and 100%, trends across months, and CSV export.';

  @override
  String get whatsNew110ReceiptArchiveTitle => 'Receipt archive';

  @override
  String get whatsNew110ReceiptArchiveBody =>
      'Every receipt in one place, plus warranty dates with a reminder a month before they end.';

  @override
  String get whatsNew110BudgetTitle => 'Monthly spending limit';

  @override
  String get whatsNew110BudgetBody =>
      'Set a monthly limit in Money and see what\'s left as you add expenses.';

  @override
  String get whatsNew110ReceiptTitle => 'Scan receipts';

  @override
  String get whatsNew110ReceiptBody =>
      'Photograph a receipt to fill in the total and date — the photo stays with the expense.';

  @override
  String get whatsNew110ScanListTitle => 'Scan a shopping list';

  @override
  String get whatsNew110ScanListBody =>
      'Photograph a handwritten list and its items are added straight to yours.';

  @override
  String get whatsNew110CalendarWidgetsTitle => 'Calendar widgets';

  @override
  String get whatsNew110CalendarWidgetsBody =>
      'Your next date on a small widget, or the week ahead on a bigger one.';

  @override
  String get whatsNew110WeeklyCheckInTitle => 'Weekly check-in';

  @override
  String get whatsNew110WeeklyCheckInBody =>
      'A short look at your shared week, every Sunday.';

  @override
  String get whatsNew110MomentsTitle => 'Thank-yous & monthly recap';

  @override
  String get whatsNew110MomentsBody =>
      'Send a quick thank-you and see what you got done together in a monthly recap.';

  @override
  String get whatsNew110CalendarFixesTitle => 'Calendar fixes';

  @override
  String get whatsNew110CalendarFixesBody =>
      'Events keep the date you picked, and countdowns are right.';

  @override
  String get widgetNothingPlanned => 'Nothing planned';

  @override
  String get widgetAddDateHint => 'Add a date';

  @override
  String get thanksAction => 'Thanks';

  @override
  String get thanksDone => 'Thanked';

  @override
  String activityThankedYou(String name, String what) {
    return '$name thanked you for $what';
  }

  @override
  String activityThankedYouPlain(String name) {
    return '$name thanked you';
  }

  @override
  String get notifThanks => 'Thank-yous';

  @override
  String recapTitleTogether(String month) {
    return 'Your $month together';
  }

  @override
  String recapTitleSolo(String month) {
    return 'Your $month';
  }

  @override
  String get recapCardSubtitle => 'See how it went';

  @override
  String get recapCardSubtitleSolo => 'See how it went';

  @override
  String get recapDismiss => 'Hide recap';

  @override
  String get recapIntroBody => 'Here is what the two of you got done.';

  @override
  String get recapIntroBodySolo => 'A look back, just for you.';

  @override
  String recapDatesLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dates on your calendar',
      one: 'date on your calendar',
    );
    return '$_temp0';
  }

  @override
  String recapTickedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items ticked off',
      one: 'item ticked off',
    );
    return '$_temp0';
  }

  @override
  String recapListsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lists completed',
      one: 'list completed',
    );
    return '$_temp0';
  }

  @override
  String get recapSpentTogether => 'spent together';

  @override
  String get recapSpent => 'spent';

  @override
  String get recapWhereItWent => 'Where it went';

  @override
  String recapChangeLess(int percent) {
    return '$percent% less than the month before';
  }

  @override
  String recapChangeMore(int percent) {
    return '$percent% more than the month before';
  }

  @override
  String get recapChangeSame => 'About the same as the month before';

  @override
  String recapGoalAt(String name, int percent) {
    return '$name is at $percent%';
  }

  @override
  String recapGoalSaved(String amount) {
    return '$amount saved over the month';
  }

  @override
  String recapGoalReached(String name) {
    return 'Goal reached: $name';
  }

  @override
  String recapThanksLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'thank-yous exchanged',
      one: 'thank-you exchanged',
    );
    return '$_temp0';
  }

  @override
  String recapHighlightBusiestWeek(String range) {
    return 'Your busiest week was $range';
  }

  @override
  String recapHighlightTopList(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Most ticked off: $name ($_temp0)';
  }

  @override
  String get recapYou => 'You';

  @override
  String get recapDone => 'Done';

  @override
  String get goalCelebrationTitle => 'Goal reached!';

  @override
  String goalCelebrationBody(String name) {
    return 'You reached $name together.';
  }

  @override
  String goalCelebrationBodySolo(String name) {
    return 'You reached $name.';
  }

  @override
  String get goalCelebrationButton => 'Great';

  @override
  String get checkinCardTitle => 'Your shared week';

  @override
  String get checkinCardTitleSolo => 'Your week';

  @override
  String get checkinCardBody =>
      'Look back at the week and ahead to the next. It takes two minutes.';

  @override
  String get checkinCardAction => 'Start';

  @override
  String get checkinSkip => 'Skip';

  @override
  String get checkinLoadError =>
      'Could not put your week together. Try again in a moment.';

  @override
  String get checkinSectionGoals => 'Savings goals';

  @override
  String get checkinWeekHeadline => 'Here is your shared week';

  @override
  String get checkinWeekHeadlineSolo => 'Here is your week';

  @override
  String checkinEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0 on the calendar';
  }

  @override
  String checkinMore(int count) {
    return '+$count more';
  }

  @override
  String checkinTicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items ticked off',
      one: '1 item ticked off',
    );
    return '$_temp0';
  }

  @override
  String checkinTickedSplit(int me, int partner, String name) {
    return 'You: $me · $name: $partner';
  }

  @override
  String checkinAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new items added',
      one: '1 new item added',
    );
    return '$_temp0';
  }

  @override
  String checkinMoneyHeadline(String amount) {
    return '$amount spent this week';
  }

  @override
  String checkinMoneyExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return 'across $_temp0';
  }

  @override
  String checkinMoneyTop(String category, String amount) {
    return 'Biggest category: $category ($amount)';
  }

  @override
  String checkinBudgetLeft(String amount, String month, String perDay) {
    return '$amount left for the rest of $month, ≈ $perDay a day';
  }

  @override
  String checkinBudgetLeftOnly(String amount, String month) {
    return '$amount left for the rest of $month';
  }

  @override
  String checkinBudgetOver(String amount, String month) {
    return '$amount over your limit for $month';
  }

  @override
  String checkinBudgetUsedUp(String month) {
    return 'Your limit for $month is used up';
  }

  @override
  String get checkinGoalsHeadline => 'How your goals are doing';

  @override
  String checkinGoalDelta(String amount) {
    return '$amount this week';
  }

  @override
  String checkinGoalProgress(int percent) {
    return '$percent% of the way there';
  }

  @override
  String get checkinGoalReached => 'Goal reached';

  @override
  String get checkinGoalCrossed => 'Goal reached this week';

  @override
  String get checkinAheadHeadline => 'A look at the week ahead';

  @override
  String get checkinAheadEvents => 'Events';

  @override
  String get checkinAheadPayments => 'Payments due';

  @override
  String get checkinAheadItems => 'Items due';

  @override
  String get checkinQuietTitle => 'A quiet week';

  @override
  String get checkinQuietBody =>
      'Not much to report, and that is perfectly fine. Enjoy the calm.';

  @override
  String get checkinDoneTitle => 'All caught up';

  @override
  String get checkinDoneBody => 'See you next Sunday.';

  @override
  String get checkinNotificationTitle => 'Your shared week is ready';

  @override
  String get checkinNotificationTitleSolo => 'Your week is ready';

  @override
  String get checkinNotificationBody =>
      'Take two minutes to look back and ahead.';

  @override
  String get notifWeeklyCheckin => 'Weekly check-in on Sundays';

  @override
  String get plusBenefitScan => 'Scan receipts and shopping lists';

  @override
  String get plusBenefitReceipts => 'Receipt archive and warranty reminders';

  @override
  String get scanReceiptAction => 'Scan receipt';

  @override
  String get scanListAction => 'Scan a list';

  @override
  String get scanReading => 'Reading…';

  @override
  String get scanReceiptFilledBoth =>
      'Amount and date filled in from your receipt. Please check them before saving.';

  @override
  String get scanReceiptFilledAmount =>
      'Amount filled in from your receipt. Please check it before saving.';

  @override
  String get scanReceiptNoTotal =>
      'We couldn\'t find the total on this receipt. Type it in; the photo stays with the expense.';

  @override
  String get scanListNoItems =>
      'We couldn\'t find any items in this photo. Try a clearer one.';

  @override
  String get scanListReviewTitle => 'Items found';

  @override
  String get scanListReviewHint => 'Edit or untick anything you don\'t need.';

  @override
  String scanListAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items',
      one: 'Add 1 item',
    );
    return '$_temp0';
  }

  @override
  String get scanFeedbackQuestion => 'Did the scan get it right?';

  @override
  String get scanFeedbackThanks => 'Thanks for letting us know!';

  @override
  String get scanFeedbackGood => 'Yes, it got it right';

  @override
  String get scanFeedbackBad => 'No, it got it wrong';

  @override
  String get scanFeedbackAddComment => 'Add a comment';

  @override
  String get scanFeedbackEditComment => 'Edit comment';

  @override
  String get scanFeedbackCommentTitle => 'Tell us more';

  @override
  String get scanFeedbackCommentHint =>
      'What was right or wrong? The shop, handwriting, language…';

  @override
  String get scanFeedbackSend => 'Send';

  @override
  String get receiptAttachFailed =>
      'Saved, but the receipt photo couldn\'t be attached.';

  @override
  String get receiptPhotoLoadFailed =>
      'Couldn\'t load this photo. Check your connection and try again.';

  @override
  String get receiptsTitle => 'Receipts';

  @override
  String get receiptsSearchHint => 'Search receipts';

  @override
  String get receiptsAllMonths => 'All months';

  @override
  String get receiptsMonthPickerTitle => 'Filter by month';

  @override
  String get receiptsEmptyTitle => 'No receipts yet';

  @override
  String get receiptsEmptyBody =>
      'Photos you attach to expenses or capture by scanning a receipt will show up here.';

  @override
  String get receiptsFilteredEmptyTitle => 'No matching receipts';

  @override
  String get receiptsFilteredEmptyBody =>
      'Try clearing your search or filters.';

  @override
  String get receiptsClearFilters => 'Clear filters';

  @override
  String get receiptsOpenExpense => 'Open expense';

  @override
  String get warrantiesTitle => 'Warranties';

  @override
  String allWarrantiesRow(int count) {
    return 'All warranties ($count)';
  }

  @override
  String get allWarrantiesTitle => 'All warranties';

  @override
  String get warrantiesActiveSection => 'Active';

  @override
  String get warrantiesExpiredSection => 'Expired';

  @override
  String get warrantyEndsToday => 'Ends today';

  @override
  String warrantyDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String warrantyMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months left',
      one: '1 month left',
    );
    return '$_temp0';
  }

  @override
  String warrantyYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years left',
      one: '1 year left',
    );
    return '$_temp0';
  }

  @override
  String get warrantyExpired => 'Expired';

  @override
  String get warrantyChip => 'Warranty';

  @override
  String warrantyUntil(String date) {
    return 'Warranty until $date';
  }

  @override
  String get warrantyPickerTitle => 'Warranty';

  @override
  String get warrantyPreset1Year => '1 year';

  @override
  String get warrantyPreset2Years => '2 years';

  @override
  String get warrantyPreset3Years => '3 years';

  @override
  String get warrantyPickDate => 'Pick a date';

  @override
  String get warrantyRemove => 'Remove warranty';

  @override
  String get warrantyNotificationTitle => 'Warranty ending soon';

  @override
  String warrantyNotificationBody(String title, String date) {
    return 'Warranty for $title ends on $date';
  }

  @override
  String get categoryActionRename => 'Rename';

  @override
  String get categoryActionSetBudget => 'Set monthly budget';

  @override
  String get categoryActionEditBudget => 'Edit monthly budget';

  @override
  String get categoryActionDelete => 'Delete';

  @override
  String categoryBudgetSheetTitle(String category) {
    return 'Budget for $category';
  }

  @override
  String get categoryBudgetRemove => 'Remove budget';

  @override
  String get categoryBudgetsTitle => 'Category budgets';

  @override
  String get categoryBudgetsSeeAll => 'See all';

  @override
  String categoryBudgetPreviewLeft(String category, String amount) {
    return '$category: $amount left this month';
  }

  @override
  String categoryBudgetPreviewLeftAfter(String category, String amount) {
    return '$category: $amount left after this';
  }

  @override
  String categoryBudgetPreviewOver(String category, String amount) {
    return '$category: $amount over';
  }

  @override
  String get categoryBudgetAlertTitle => 'Budget alert';

  @override
  String categoryBudgetAlert80(String category) {
    return '$category: 80% of this month\'s budget used';
  }

  @override
  String categoryBudgetAlert100(String category) {
    return '$category: 100% of this month\'s budget reached';
  }

  @override
  String get notifBudgetAlerts => 'Budget alerts';

  @override
  String get trendsTitle => 'Trends';

  @override
  String get trendsRange6 => '6 months';

  @override
  String get trendsRange12 => '12 months';

  @override
  String get trendsAllCategories => 'All';

  @override
  String trendsMoreThanAverage(String amount, int months) {
    return '$amount more than your $months-month average';
  }

  @override
  String trendsLessThanAverage(String amount, int months) {
    return '$amount less than your $months-month average';
  }

  @override
  String trendsSameAsAverage(int months) {
    return 'Right on your $months-month average';
  }

  @override
  String trendsAverageLabel(String amount) {
    return 'Avg $amount';
  }

  @override
  String trendsEmptyCaption(int months) {
    return 'No spending in the last $months months';
  }

  @override
  String trendsBarSemantics(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get exportTransactionsAction => 'Export transactions';

  @override
  String get exportRangeThisMonth => 'This month';

  @override
  String get exportRangeLast3Months => 'Last 3 months';

  @override
  String get exportRangeThisYear => 'This year';

  @override
  String get exportRangeEverything => 'Everything';

  @override
  String get exportFailed => 'Couldn\'t create the export file. Try again.';

  @override
  String get csvColDate => 'Date';

  @override
  String get csvColType => 'Type';

  @override
  String get csvColCategory => 'Category';

  @override
  String get csvColNote => 'Title / Note';

  @override
  String get csvColAmount => 'Amount';

  @override
  String get csvColCurrency => 'Currency';

  @override
  String get csvColPaidBy => 'Paid by';

  @override
  String get csvColFund => 'Fund';

  @override
  String get csvColReceipt => 'Receipt';

  @override
  String get csvColWarrantyUntil => 'Warranty until';

  @override
  String get csvTypeExpense => 'Expense';

  @override
  String get csvTypeIncome => 'Income';

  @override
  String get csvTypeFundDeposit => 'Fund deposit';

  @override
  String get csvTypeFundWithdrawal => 'Fund withdrawal';

  @override
  String get csvYes => 'Yes';

  @override
  String get csvNo => 'No';

  @override
  String get trendsTooNewCaption => 'Your trend fills in as the months go by';

  @override
  String get phoneExportNewCalendarNotGoogle =>
      'Not shown in Google Calendar. To see Oboje\'s events there, pick a Google calendar below.';

  @override
  String phoneExportNotInGoogle(String name) {
    return 'Oboje\'s events go to “$name”, which Google Calendar doesn\'t show. Use a Google calendar to see them there too.';
  }

  @override
  String get phoneExportMoveToGoogle => 'Use a Google calendar';

  @override
  String get calendarSyncTooltip => 'Sync with your calendar';

  @override
  String get calendarSyncSheetTitle => 'Calendar sync';

  @override
  String get calendarSyncSheetHint =>
      'Show your phone\'s calendars in Oboje, and add Oboje\'s events to Google, iCloud or another calendar on this phone. Changes made there come back to Oboje.';
}
