import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hr'),
    Locale('it'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Oboje'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get tabLists;

  /// No description provided for @tabFinance.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tabFinance;

  /// No description provided for @tabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tabCalendar;

  /// No description provided for @emptyHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get emptyHomeTitle;

  /// No description provided for @emptyHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add a list, an expense or a date with the + button.'**
  String get emptyHomeBody;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get quickAddTitle;

  /// No description provided for @quickAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickAddExpense;

  /// No description provided for @quickAddExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Amount, category, who paid'**
  String get quickAddExpenseHint;

  /// No description provided for @quickAddListItem.
  ///
  /// In en, this message translates to:
  /// **'List item'**
  String get quickAddListItem;

  /// No description provided for @quickAddListItemHint.
  ///
  /// In en, this message translates to:
  /// **'Into any of your lists'**
  String get quickAddListItemHint;

  /// No description provided for @quickAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get quickAddEvent;

  /// No description provided for @quickAddEventHint.
  ///
  /// In en, this message translates to:
  /// **'Date, time, optional pin'**
  String get quickAddEventHint;

  /// No description provided for @emptyListsTitle.
  ///
  /// In en, this message translates to:
  /// **'No lists yet'**
  String get emptyListsTitle;

  /// No description provided for @emptyListsBody.
  ///
  /// In en, this message translates to:
  /// **'Create one and it shows up on your partner\'s phone too.'**
  String get emptyListsBody;

  /// No description provided for @emptyListsBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Create one and start ticking things off.'**
  String get emptyListsBodySolo;

  /// No description provided for @emptyListsAction.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get emptyListsAction;

  /// No description provided for @listsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get listsTitle;

  /// No description provided for @newList.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get newList;

  /// No description provided for @listName.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listName;

  /// No description provided for @listTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get listTypeLabel;

  /// No description provided for @listTypeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get listTypeSimple;

  /// No description provided for @listTypeSimpleHint.
  ///
  /// In en, this message translates to:
  /// **'Quick checklist'**
  String get listTypeSimpleHint;

  /// No description provided for @listTypeComplex.
  ///
  /// In en, this message translates to:
  /// **'Complex'**
  String get listTypeComplex;

  /// No description provided for @listTypeComplexHint.
  ///
  /// In en, this message translates to:
  /// **'Notes, photos, cost, due dates'**
  String get listTypeComplexHint;

  /// No description provided for @templateStartFrom.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get templateStartFrom;

  /// No description provided for @templateItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String templateItemCount(int count);

  /// No description provided for @templateGroceries.
  ///
  /// In en, this message translates to:
  /// **'Weekly groceries'**
  String get templateGroceries;

  /// Template list items, separated by |, in list order.
  ///
  /// In en, this message translates to:
  /// **'Milk|Bread|Eggs|Fruit|Vegetables|Coffee|Pasta|Cheese|Toilet paper'**
  String get templateGroceriesItems;

  /// No description provided for @templateTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip packing'**
  String get templateTrip;

  /// Template list items, separated by |, in list order.
  ///
  /// In en, this message translates to:
  /// **'Passports|Phone chargers|Toothbrushes|Medicines|Sunglasses|Swimwear|Travel adapter|Snacks for the road|Something to read'**
  String get templateTripItems;

  /// No description provided for @templateHosting.
  ///
  /// In en, this message translates to:
  /// **'Hosting dinner'**
  String get templateHosting;

  /// Template list items, separated by |, in list order.
  ///
  /// In en, this message translates to:
  /// **'Plan the menu|Drinks|Snacks|Ice|Tidy the living room|Extra chairs|Playlist|Candles'**
  String get templateHostingItems;

  /// No description provided for @templateGifts.
  ///
  /// In en, this message translates to:
  /// **'Gift ideas'**
  String get templateGifts;

  /// Template list items, separated by |, in list order.
  ///
  /// In en, this message translates to:
  /// **'A book they\'d love|Concert or theatre tickets|Something cosy to wear|A day out together|Something for the home|A handwritten card'**
  String get templateGiftsItems;

  /// No description provided for @templateMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving house'**
  String get templateMoving;

  /// Template list items, separated by |, in list order.
  ///
  /// In en, this message translates to:
  /// **'Book the movers|Boxes and tape|Label every box|Change your address|Move the internet|Read the meters|Clean the old place|Hand back the keys'**
  String get templateMovingItems;

  /// No description provided for @templateCleaning.
  ///
  /// In en, this message translates to:
  /// **'Spring cleaning'**
  String get templateCleaning;

  /// Template list items, separated by |, in list order.
  ///
  /// In en, this message translates to:
  /// **'Windows|Fridge|Oven|Wardrobes|Under the beds|Balcony|Curtains|Bathroom tiles'**
  String get templateCleaningItems;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @itemsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All done} =1{1 left} other{{count} left}}'**
  String itemsLeft(int count);

  /// No description provided for @itemsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String itemsDone(int done, int total);

  /// No description provided for @estimatedSuffix.
  ///
  /// In en, this message translates to:
  /// **'{amount} est.'**
  String estimatedSuffix(String amount);

  /// No description provided for @listDeleted.
  ///
  /// In en, this message translates to:
  /// **'List deleted'**
  String get listDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @doneSection.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneSection;

  /// No description provided for @sharedWith.
  ///
  /// In en, this message translates to:
  /// **'shared with {name}'**
  String sharedWith(String name);

  /// No description provided for @sharedWithPartner.
  ///
  /// In en, this message translates to:
  /// **'shared with your partner'**
  String get sharedWithPartner;

  /// No description provided for @renameList.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get renameList;

  /// No description provided for @deleteList.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get deleteList;

  /// No description provided for @deleteListConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This can\'t be undone.'**
  String deleteListConfirm(String name);

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Item deleted'**
  String get itemDeleted;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get chooseFromLibrary;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @dueLabel.
  ///
  /// In en, this message translates to:
  /// **'due {date}'**
  String dueLabel(String date);

  /// No description provided for @emptyFinanceTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get emptyFinanceTitle;

  /// No description provided for @emptyFinanceBody.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one in three seconds.'**
  String get emptyFinanceBody;

  /// No description provided for @emptyFinanceAction.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get emptyFinanceAction;

  /// No description provided for @emptyCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get emptyCalendarTitle;

  /// No description provided for @emptyCalendarBody.
  ///
  /// In en, this message translates to:
  /// **'Add a date you both should remember.'**
  String get emptyCalendarBody;

  /// No description provided for @emptyCalendarBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Add a date you want to remember.'**
  String get emptyCalendarBodySolo;

  /// No description provided for @emptyCalendarAction.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get emptyCalendarAction;

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get syncWaiting;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Some changes could not be saved. We will keep trying.'**
  String get syncError;

  /// No description provided for @offlineBar.
  ///
  /// In en, this message translates to:
  /// **'Offline · changes will sync later'**
  String get offlineBar;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Productivity for two. Lists, money and plans in one place.'**
  String get welcomeTagline;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get continueWithEmail;

  /// No description provided for @termsCaptionLead.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the '**
  String get termsCaptionLead;

  /// No description provided for @termsCaptionTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get termsCaptionTerms;

  /// No description provided for @termsCaptionJoin.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get termsCaptionJoin;

  /// No description provided for @termsCaptionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get termsCaptionPrivacy;

  /// No description provided for @termsCaptionEnd.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get termsCaptionEnd;

  /// No description provided for @legalLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page. Please try again.'**
  String get legalLinkFailed;

  /// No description provided for @emailAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailAuthTitle;

  /// No description provided for @emailAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in, or create an account for the two of you.'**
  String get emailAuthSubtitle;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox.'**
  String get resetEmailSent;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get profileSetupTitle;

  /// No description provided for @profileSetupNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profileSetupNameHint;

  /// No description provided for @profilePhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profilePhotoChange;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profilePhotoRemove;

  /// No description provided for @profileNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get profileNameRequired;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @pairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get pairingTitle;

  /// No description provided for @pairingInviteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your partner. Once they enter it, you both see everything here. It works for 24 hours.'**
  String get pairingInviteSubtitle;

  /// No description provided for @pairingExpiresCaption.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String pairingExpiresCaption(String date);

  /// No description provided for @pairingNewCode.
  ///
  /// In en, this message translates to:
  /// **'Expired. Get a new code'**
  String get pairingNewCode;

  /// No description provided for @pairingShareInvite.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get pairingShareInvite;

  /// No description provided for @pairingCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get pairingCopyCode;

  /// No description provided for @pairingInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join me on {appName}! Get the app here: https://oboje.app/get\nThen choose \"I have a code\" and enter {code}.'**
  String pairingInviteMessage(String appName, String code);

  /// No description provided for @pairingCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get pairingCodeCopied;

  /// No description provided for @pairingHaveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get pairingHaveCode;

  /// No description provided for @pairingShowMyCode.
  ///
  /// In en, this message translates to:
  /// **'Show my code'**
  String get pairingShowMyCode;

  /// No description provided for @pairingContinueSolo.
  ///
  /// In en, this message translates to:
  /// **'Continue on my own'**
  String get pairingContinueSolo;

  /// No description provided for @pairingCurrencyPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose currency'**
  String get pairingCurrencyPickerTitle;

  /// No description provided for @currencyPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by code, name or symbol'**
  String get currencyPickerSearchHint;

  /// No description provided for @currencyPickerCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get currencyPickerCommon;

  /// No description provided for @currencyPickerAll.
  ///
  /// In en, this message translates to:
  /// **'All currencies'**
  String get currencyPickerAll;

  /// No description provided for @currencyPickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No currency found'**
  String get currencyPickerNoResults;

  /// No description provided for @pairingEnterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-character code your partner shared.'**
  String get pairingEnterSubtitle;

  /// No description provided for @pairingConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get pairingConnect;

  /// No description provided for @pairingInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid'**
  String get pairingInvalidCode;

  /// No description provided for @pairingExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired'**
  String get pairingExpired;

  /// No description provided for @pairingOwnCode.
  ///
  /// In en, this message translates to:
  /// **'That is your own code'**
  String get pairingOwnCode;

  /// No description provided for @pairingAlreadyPaired.
  ///
  /// In en, this message translates to:
  /// **'You are already connected'**
  String get pairingAlreadyPaired;

  /// No description provided for @pairingCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Your space and theirs use different currencies, so your money can’t move over. You can start fresh instead.'**
  String get pairingCurrencyMismatch;

  /// No description provided for @pairingSyncIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Your changes could not be sent yet. Check your connection and try again.'**
  String get pairingSyncIncomplete;

  /// No description provided for @pairingUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get pairingUnknownError;

  /// Main button on the welcome screen: use the app right away, nothing leaves the phone.
  ///
  /// In en, this message translates to:
  /// **'Start without an account'**
  String get guestStart;

  /// Small divider text on the welcome screen between the guest button and the sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'or sign in'**
  String get guestOrSignIn;

  /// Title of the screen where someone using the app without an account creates one or signs in.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get guestAccountTitle;

  /// Under guestAccountTitle, when the person wanted to invite someone.
  ///
  /// In en, this message translates to:
  /// **'You need an account to invite someone. Your lists, money and dates come with you.'**
  String get guestAccountBodyInvite;

  /// Under guestAccountTitle, when the person wanted to buy Oboje Plus.
  ///
  /// In en, this message translates to:
  /// **'You need an account for Oboje Plus. Your lists, money and dates come with you.'**
  String get guestAccountBodyPlus;

  /// Under guestAccountTitle, when opened from Settings.
  ///
  /// In en, this message translates to:
  /// **'Your lists, money and dates come with you, and stay safe if you lose this phone.'**
  String get guestAccountBodySettings;

  /// After signing in to an account that already has a space: whether to add the things entered before signing in.
  ///
  /// In en, this message translates to:
  /// **'Add what you entered on this phone?'**
  String get guestDataTitle;

  /// Under guestDataTitle.
  ///
  /// In en, this message translates to:
  /// **'This account already has a space. We can add your lists, money and dates to it. Everyone in the space will see them.'**
  String get guestDataBody;

  /// Extra note when the currencies differ. {currency} is a code such as EUR.
  ///
  /// In en, this message translates to:
  /// **'Your expenses and income can\'t be added, because that space uses {currency}. They will be deleted.'**
  String guestDataMoneyStays(String currency);

  /// Primary button on the guestDataTitle screen.
  ///
  /// In en, this message translates to:
  /// **'Add them'**
  String get guestDataBring;

  /// Secondary button on the guestDataTitle screen: what was entered before signing in is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete them'**
  String get guestDataLeave;

  /// Confirmation after tapping guestDataLeave.
  ///
  /// In en, this message translates to:
  /// **'What you entered on this phone before signing in will be deleted. This can\'t be undone.'**
  String get guestDataLeaveConfirmBody;

  /// Settings: the person uses the app without an account.
  ///
  /// In en, this message translates to:
  /// **'No account yet'**
  String get settingsGuestTitle;

  /// Under settingsGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Everything is only on this phone. Create an account to keep it safe and share it.'**
  String get settingsGuestHint;

  /// Settings row that opens the account screen.
  ///
  /// In en, this message translates to:
  /// **'Create account or sign in'**
  String get settingsGuestAccount;

  /// Destructive Settings row for someone without an account.
  ///
  /// In en, this message translates to:
  /// **'Delete everything on this phone'**
  String get settingsGuestErase;

  /// Confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get settingsGuestEraseTitle;

  /// Confirmation body.
  ///
  /// In en, this message translates to:
  /// **'Your lists, money and dates will be deleted from this phone. There is no copy anywhere else.'**
  String get settingsGuestEraseBody;

  /// Confirmation button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get settingsGuestEraseConfirm;

  /// No description provided for @bringDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your lists, money and dates into the shared space?'**
  String get bringDataTitle;

  /// No description provided for @bringDataBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you added on your own moves over, and you both see it. Or start fresh: your own lists, money and dates are kept aside and come back if you ever disconnect.'**
  String get bringDataBody;

  /// No description provided for @bringDataBring.
  ///
  /// In en, this message translates to:
  /// **'Bring it over'**
  String get bringDataBring;

  /// No description provided for @bringDataFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get bringDataFresh;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsProfileSection.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get settingsProfileSection;

  /// No description provided for @settingsPartnerSection.
  ///
  /// In en, this message translates to:
  /// **'PARTNER'**
  String get settingsPartnerSection;

  /// No description provided for @settingsInvitePartner.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner'**
  String get settingsInvitePartner;

  /// No description provided for @settingsInvitePartnerHint.
  ///
  /// In en, this message translates to:
  /// **'Share a code to plan together'**
  String get settingsInvitePartnerHint;

  /// No description provided for @settingsPartnershipSection.
  ///
  /// In en, this message translates to:
  /// **'PARTNERSHIP'**
  String get settingsPartnershipSection;

  /// No description provided for @settingsSpaceSection.
  ///
  /// In en, this message translates to:
  /// **'YOUR SPACE'**
  String get settingsSpaceSection;

  /// No description provided for @settingsAccountSection.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT'**
  String get settingsAccountSection;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsLegalSection.
  ///
  /// In en, this message translates to:
  /// **'LEGAL'**
  String get settingsLegalSection;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTerms;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// Settings switch: opt in/out of anonymous product analytics (MightyS Pulse).
  ///
  /// In en, this message translates to:
  /// **'Share anonymous usage data'**
  String get settingsAnalytics;

  /// No description provided for @settingsAnalyticsHint.
  ///
  /// In en, this message translates to:
  /// **'Helps us see which features people use. No ads, nothing you write, no device IDs.'**
  String get settingsAnalyticsHint;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get settingsHaptics;

  /// No description provided for @settingsPhoneCalendars.
  ///
  /// In en, this message translates to:
  /// **'Phone calendars'**
  String get settingsPhoneCalendars;

  /// No description provided for @settingsPhoneCalendarsHint.
  ///
  /// In en, this message translates to:
  /// **'Show events from your phone\'s calendars next to your shared ones. They stay on this phone and are never shared.'**
  String get settingsPhoneCalendarsHint;

  /// No description provided for @settingsPhoneCalendarsDenied.
  ///
  /// In en, this message translates to:
  /// **'Oboje can\'t see your calendars. You can allow it in your phone\'s settings whenever you like.'**
  String get settingsPhoneCalendarsDenied;

  /// No description provided for @settingsPhoneCalendarsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get settingsPhoneCalendarsOpenSettings;

  /// No description provided for @settingsPhoneCalendarsPick.
  ///
  /// In en, this message translates to:
  /// **'Calendars to show'**
  String get settingsPhoneCalendarsPick;

  /// No description provided for @settingsPhoneCalendarsNone.
  ///
  /// In en, this message translates to:
  /// **'No calendars found on this phone.'**
  String get settingsPhoneCalendarsNone;

  /// Settings > Phone calendars: switch that adds Oboje's events to a calendar on the phone and keeps them in step both ways (Plus).
  ///
  /// In en, this message translates to:
  /// **'Add Oboje events to my calendar'**
  String get phoneExport;

  /// No description provided for @phoneExportHint.
  ///
  /// In en, this message translates to:
  /// **'Your events show up in your phone\'s calendar and stay in step both ways.'**
  String get phoneExportHint;

  /// No description provided for @phoneExportExplainerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Oboje events, in your calendar'**
  String get phoneExportExplainerTitle;

  /// Explainer sheet before turning the export on. “Just me” is the name of the personal-event option.
  ///
  /// In en, this message translates to:
  /// **'Oboje adds your shared events, and your own “just me” ones, to a calendar on this phone. Your partner\'s “just me” events stay private.'**
  String get phoneExportExplainerShared;

  /// No description provided for @phoneExportExplainerBothWays.
  ///
  /// In en, this message translates to:
  /// **'Change the title, time or place there and Oboje updates it for both of you. Delete one there and it\'s deleted in Oboje too, with a moment to undo.'**
  String get phoneExportExplainerBothWays;

  /// No description provided for @phoneExportExplainerOff.
  ///
  /// In en, this message translates to:
  /// **'Turn it off any time and Oboje takes its events out of your calendar again.'**
  String get phoneExportExplainerOff;

  /// No description provided for @phoneExportContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get phoneExportContinue;

  /// No description provided for @phoneExportPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a calendar'**
  String get phoneExportPickTitle;

  /// No description provided for @phoneExportNewCalendar.
  ///
  /// In en, this message translates to:
  /// **'New calendar “Oboje”'**
  String get phoneExportNewCalendar;

  /// No description provided for @phoneExportNewCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps Oboje\'s events together'**
  String get phoneExportNewCalendarHint;

  /// Caption under the 'New calendar' option on Android: the new calendar is not backed up to an account.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get phoneExportNewCalendarLocal;

  /// No description provided for @phoneExportUseCalendar.
  ///
  /// In en, this message translates to:
  /// **'Use this calendar'**
  String get phoneExportUseCalendar;

  /// No description provided for @phoneExportCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone couldn\'t make a new calendar. Pick one of yours instead.'**
  String get phoneExportCreateFailed;

  /// No description provided for @phoneExportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That calendar can\'t take new events. Pick another one.'**
  String get phoneExportUnavailable;

  /// No description provided for @phoneExportAccountLocal.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get phoneExportAccountLocal;

  /// No description provided for @phoneExportAccountOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get phoneExportAccountOther;

  /// Status row under the export switch, e.g. 'Calendar: Oboje · 14 events'. Tapping it changes the calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar: {name} · {count, plural, =1{1 event} other{{count} events}}'**
  String phoneExportStatus(String name, int count);

  /// Appended to the status row, e.g. 'synced 2 min ago'; {time} is a relative time such as '2 min ago'.
  ///
  /// In en, this message translates to:
  /// **'synced {time}'**
  String phoneExportSynced(String time);

  /// No description provided for @phoneExportSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get phoneExportSyncing;

  /// No description provided for @phoneExportSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get phoneExportSyncNow;

  /// No description provided for @phoneExportChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose another calendar'**
  String get phoneExportChangeHint;

  /// Shown when the sync paused itself because many copies vanished from the phone calendar at once.
  ///
  /// In en, this message translates to:
  /// **'Paused: many Oboje events disappeared from your calendar at once. Nothing was deleted in Oboje.'**
  String get phoneExportPausedMassDelete;

  /// No description provided for @phoneExportPausedCalendarMissing.
  ///
  /// In en, this message translates to:
  /// **'Paused: the calendar Oboje used is gone. Choose another one to carry on.'**
  String get phoneExportPausedCalendarMissing;

  /// No description provided for @phoneExportPausedPermission.
  ///
  /// In en, this message translates to:
  /// **'Paused: Oboje can no longer reach your calendar.'**
  String get phoneExportPausedPermission;

  /// No description provided for @phoneExportResume.
  ///
  /// In en, this message translates to:
  /// **'Add them back'**
  String get phoneExportResume;

  /// No description provided for @phoneExportChooseCalendar.
  ///
  /// In en, this message translates to:
  /// **'Choose a calendar'**
  String get phoneExportChooseCalendar;

  /// No description provided for @phoneExportAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get phoneExportAllowAccess;

  /// No description provided for @phoneExportPlusLapsed.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Plus. Your events stay in your calendar as they are.'**
  String get phoneExportPlusLapsed;

  /// No description provided for @phoneExportNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'Oboje needs full access to your calendars to add events. You can allow it in your phone\'s settings.'**
  String get phoneExportNeedsAccess;

  /// No description provided for @phoneExportRemoved.
  ///
  /// In en, this message translates to:
  /// **'Oboje\'s events were taken out of your calendar.'**
  String get phoneExportRemoved;

  /// Snackbar with Undo when an Oboje event was deleted because its copy was deleted in the phone calendar.
  ///
  /// In en, this message translates to:
  /// **'“{title}” was deleted in your phone calendar'**
  String phoneExportDeletedInPhone(String title);

  /// No description provided for @phoneExportBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar sync paused'**
  String get phoneExportBannerTitle;

  /// Button on the Calendar tab's paused banner; opens Settings.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get phoneExportBannerReview;

  /// No description provided for @fromYourPhone.
  ///
  /// In en, this message translates to:
  /// **'From your phone'**
  String get fromYourPhone;

  /// No description provided for @deviceEventOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in Calendar'**
  String get deviceEventOpen;

  /// No description provided for @deviceEventNoTitle.
  ///
  /// In en, this message translates to:
  /// **'(No title)'**
  String get deviceEventNoTitle;

  /// No description provided for @deviceEventReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this. Edit it in your Calendar app.'**
  String get deviceEventReadOnlyNote;

  /// No description provided for @settingsDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get settingsDisconnect;

  /// No description provided for @settingsDisconnectConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect from {name}?'**
  String settingsDisconnectConfirmTitle(String name);

  /// No description provided for @settingsDisconnectConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your shared lists, expenses and events stay behind and won’t be shown to either of you any more. You’ll each go back to your own space.'**
  String get settingsDisconnectConfirmBody;

  /// No description provided for @settingsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settingsCancel;

  /// No description provided for @settingsConnectedSince.
  ///
  /// In en, this message translates to:
  /// **'Connected since {date}'**
  String settingsConnectedSince(String date);

  /// No description provided for @settingsCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrencyLabel;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutUnsyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out with unsynced changes?'**
  String get settingsSignOutUnsyncedTitle;

  /// No description provided for @settingsSignOutUnsyncedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not been synced and will be lost if you sign out.} other{{count} changes have not been synced and will be lost if you sign out.}}'**
  String settingsSignOutUnsyncedBody(int count);

  /// No description provided for @settingsSignOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get settingsSignOutAnyway;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteAccountTitle;

  /// No description provided for @settingsDeleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your {appName} account and your profile, and signs you out of every device. It cannot be undone.\n\nYour partner keeps the space you shared, with all your lists, money and dates, as their own. What you did only for yourself is erased.\n\nChanges that have not synced yet may be lost.'**
  String settingsDeleteAccountBody(String appName);

  /// No description provided for @settingsDeleteAccountBodySolo.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your {appName} account and your profile, and signs you out of every device. It cannot be undone.\n\nYour lists, expenses, events and attachments are erased within 30 days.\n\nChanges that have not synced yet may be lost.'**
  String settingsDeleteAccountBodySolo(String appName);

  /// No description provided for @settingsDeleteAccountTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type {phrase} to confirm'**
  String settingsDeleteAccountTypeHint(String phrase);

  /// No description provided for @settingsDeleteAccountPhrase.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get settingsDeleteAccountPhrase;

  /// No description provided for @settingsDeleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get settingsDeleteAccountConfirm;

  /// No description provided for @settingsDeleteAccountOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect to the internet to delete your account. Nothing was deleted.'**
  String get settingsDeleteAccountOffline;

  /// No description provided for @settingsDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not delete your account. Nothing was deleted. Please try again.'**
  String get settingsDeleteAccountFailed;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Oboje {version}'**
  String settingsVersion(String version);

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes, size, color…'**
  String get descriptionHint;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @linkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a link'**
  String get linkHint;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDueDate;

  /// No description provided for @estimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get estimatedCost;

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assignedTo;

  /// No description provided for @assigneeMe.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get assigneeMe;

  /// No description provided for @assigneePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get assigneePartner;

  /// No description provided for @formerPartner.
  ///
  /// In en, this message translates to:
  /// **'Former partner'**
  String get formerPartner;

  /// No description provided for @assigneeNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get assigneeNobody;

  /// No description provided for @markPurchased.
  ///
  /// In en, this message translates to:
  /// **'Mark as purchased'**
  String get markPurchased;

  /// No description provided for @purchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get purchased;

  /// No description provided for @undoPurchase.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoPurchase;

  /// No description provided for @purchasedSnack.
  ///
  /// In en, this message translates to:
  /// **'Added to your purchases'**
  String get purchasedSnack;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @quickAddItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get quickAddItemTitle;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @createListFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a list first'**
  String get createListFirst;

  /// No description provided for @itemAddedTo.
  ///
  /// In en, this message translates to:
  /// **'Added to {list}'**
  String itemAddedTo(String list);

  /// No description provided for @addTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransactionTitle;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncome;

  /// No description provided for @addToFund.
  ///
  /// In en, this message translates to:
  /// **'Add to fund'**
  String get addToFund;

  /// No description provided for @withdrawFromFund.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawFromFund;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @deleteTransactionAction.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get deleteTransactionAction;

  /// No description provided for @deleteTransactionConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get deleteTransactionConfirmTitle;

  /// No description provided for @deleteTransactionConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for both of you.'**
  String get deleteTransactionConfirmBody;

  /// No description provided for @discardExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this expense?'**
  String get discardExpenseTitle;

  /// No description provided for @discardEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this entry?'**
  String get discardEntryTitle;

  /// No description provided for @discardEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this event?'**
  String get discardEventTitle;

  /// No description provided for @discardEntryBody.
  ///
  /// In en, this message translates to:
  /// **'What you entered will be lost.'**
  String get discardEntryBody;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @keepEditingAction.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditingAction;

  /// No description provided for @numpadDecimal.
  ///
  /// In en, this message translates to:
  /// **'Decimal separator'**
  String get numpadDecimal;

  /// No description provided for @titleFieldHint.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get titleFieldHint;

  /// No description provided for @chipPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String chipPaidBy(String name);

  /// No description provided for @chipPaidByYou.
  ///
  /// In en, this message translates to:
  /// **'Paid by you'**
  String get chipPaidByYou;

  /// No description provided for @paidByYou.
  ///
  /// In en, this message translates to:
  /// **'paid by you'**
  String get paidByYou;

  /// No description provided for @chipDateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chipDateYesterday;

  /// No description provided for @chipDatePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get chipDatePick;

  /// No description provided for @chipDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get chipDone;

  /// No description provided for @chipPaidByTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get chipPaidByTitle;

  /// No description provided for @chipDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get chipDateTitle;

  /// No description provided for @chipCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get chipCategoryTitle;

  /// No description provided for @chipFundTitle.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get chipFundTitle;

  /// No description provided for @amountSemanticsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Amount, zero {currency}'**
  String amountSemanticsEmpty(String currency);

  /// No description provided for @amountSemanticsWhole.
  ///
  /// In en, this message translates to:
  /// **'Amount, {whole} {currency}'**
  String amountSemanticsWhole(int whole, String currency);

  /// No description provided for @amountSemanticsFraction.
  ///
  /// In en, this message translates to:
  /// **'Amount, {whole} {currency} and {fraction} {unit}'**
  String amountSemanticsFraction(
    int whole,
    String currency,
    int fraction,
    String unit,
  );

  /// No description provided for @fractionUnitCents.
  ///
  /// In en, this message translates to:
  /// **'cents'**
  String get fractionUnitCents;

  /// No description provided for @fractionUnitThousandths.
  ///
  /// In en, this message translates to:
  /// **'thousandths'**
  String get fractionUnitThousandths;

  /// No description provided for @typeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typeExpense;

  /// No description provided for @typeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get typeIncome;

  /// No description provided for @typeFund.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get typeFund;

  /// No description provided for @payerMe.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get payerMe;

  /// No description provided for @payerShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get payerShared;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get noteHint;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @addReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add receipt'**
  String get addReceipt;

  /// No description provided for @hasReceipt.
  ///
  /// In en, this message translates to:
  /// **'Has a receipt'**
  String get hasReceipt;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @chooseFund.
  ///
  /// In en, this message translates to:
  /// **'Choose a fund'**
  String get chooseFund;

  /// No description provided for @transactionSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get transactionSaved;

  /// No description provided for @editTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editTransactionTitle;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @financeTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get financeTitle;

  /// No description provided for @monthSpend.
  ///
  /// In en, this message translates to:
  /// **'{month} SPEND'**
  String monthSpend(String month);

  /// No description provided for @segmentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get segmentTransactions;

  /// No description provided for @segmentFunds.
  ///
  /// In en, this message translates to:
  /// **'Funds'**
  String get segmentFunds;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterdayLabel;

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'paid by {name}'**
  String paidBy(String name);

  /// No description provided for @newFund.
  ///
  /// In en, this message translates to:
  /// **'New fund'**
  String get newFund;

  /// No description provided for @editFund.
  ///
  /// In en, this message translates to:
  /// **'Edit fund'**
  String get editFund;

  /// No description provided for @deleteFund.
  ///
  /// In en, this message translates to:
  /// **'Delete fund'**
  String get deleteFund;

  /// No description provided for @fundNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Withdraw the balance to zero before deleting this fund.'**
  String get fundNotEmpty;

  /// No description provided for @fundInUse.
  ///
  /// In en, this message translates to:
  /// **'This fund is used by a recurring rule'**
  String get fundInUse;

  /// No description provided for @insufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Not enough in this fund.'**
  String get insufficientFunds;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'Available: {amount}'**
  String availableBalance(String amount);

  /// No description provided for @fundName.
  ///
  /// In en, this message translates to:
  /// **'Fund name'**
  String get fundName;

  /// No description provided for @fundTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get fundTarget;

  /// No description provided for @fundDeadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get fundDeadlineLabel;

  /// No description provided for @fundGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get fundGoalTitle;

  /// No description provided for @fundGoalOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get fundGoalOptional;

  /// No description provided for @fundIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get fundIconTitle;

  /// No description provided for @fundByTitle.
  ///
  /// In en, this message translates to:
  /// **'By'**
  String get fundByTitle;

  /// No description provided for @fundClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get fundClear;

  /// No description provided for @fundSaveMonthly.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} a month to reach it by {month}'**
  String fundSaveMonthly(String amount, String month);

  /// No description provided for @fundDatePassed.
  ///
  /// In en, this message translates to:
  /// **'The target date has passed'**
  String get fundDatePassed;

  /// No description provided for @fundDeadline.
  ///
  /// In en, this message translates to:
  /// **'by {date}'**
  String fundDeadline(String date);

  /// No description provided for @fundOf.
  ///
  /// In en, this message translates to:
  /// **'{current} of {target}'**
  String fundOf(String current, String target);

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @toGo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String toGo(String amount);

  /// No description provided for @fundBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'BALANCE'**
  String get fundBalanceLabel;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @emptyFundsTitle.
  ///
  /// In en, this message translates to:
  /// **'No funds yet'**
  String get emptyFundsTitle;

  /// No description provided for @emptyFundsBody.
  ///
  /// In en, this message translates to:
  /// **'Create one to start saving toward something together.'**
  String get emptyFundsBody;

  /// No description provided for @emptyFundsBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Create one to start saving toward something.'**
  String get emptyFundsBodySolo;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringTitle;

  /// No description provided for @newRecurring.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get newRecurring;

  /// No description provided for @editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring'**
  String get editRecurring;

  /// No description provided for @frequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get frequencyWeekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get frequencyYearly;

  /// No description provided for @nextRun.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String nextRun(String date);

  /// No description provided for @firstRun.
  ///
  /// In en, this message translates to:
  /// **'First run'**
  String get firstRun;

  /// No description provided for @ruleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Rule deleted'**
  String get ruleDeleted;

  /// No description provided for @emptyRecurringTitle.
  ///
  /// In en, this message translates to:
  /// **'No recurring rules yet'**
  String get emptyRecurringTitle;

  /// No description provided for @emptyRecurringBody.
  ///
  /// In en, this message translates to:
  /// **'Set one up for the bills and transfers that repeat every week, month or year.'**
  String get emptyRecurringBody;

  /// No description provided for @recurringSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get recurringSubscription;

  /// No description provided for @recurringSubscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Streaming, apps, memberships'**
  String get recurringSubscriptionHint;

  /// No description provided for @recurringSectionSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get recurringSectionSubscriptions;

  /// No description provided for @recurringSectionBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get recurringSectionBills;

  /// No description provided for @recurringSectionIncome.
  ///
  /// In en, this message translates to:
  /// **'Income and savings'**
  String get recurringSectionIncome;

  /// No description provided for @recurringEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Goes out every month'**
  String get recurringEveryMonth;

  /// No description provided for @recurringPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String recurringPerMonth(String amount);

  /// No description provided for @recurringPerYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} a year'**
  String recurringPerYear(String amount);

  /// No description provided for @recurringSubscriptionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}}'**
  String recurringSubscriptionCount(int count);

  /// No description provided for @recurringDueToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get recurringDueToday;

  /// No description provided for @recurringDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get recurringDueTomorrow;

  /// No description provided for @recurringDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in 1 day} other{in {count} days}}'**
  String recurringDueInDays(int count);

  /// No description provided for @recurringPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurringPaused;

  /// No description provided for @recurringEntryActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String recurringEntryActive(int count);

  /// No description provided for @recurringEntryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add rent, subscriptions…'**
  String get recurringEntryEmpty;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @renameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get renameCategory;

  /// No description provided for @categoryInUse.
  ///
  /// In en, this message translates to:
  /// **'This category is used by a transaction and can\'t be deleted.'**
  String get categoryInUse;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeleted;

  /// No description provided for @kindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get kindExpense;

  /// No description provided for @kindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get kindIncome;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @todayGroup.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get todayGroup;

  /// No description provided for @thisWeekGroup.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get thisWeekGroup;

  /// No description provided for @laterGroup.
  ///
  /// In en, this message translates to:
  /// **'LATER'**
  String get laterGroup;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlier;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// No description provided for @newEvent.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get newEvent;

  /// No description provided for @editEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editEvent;

  /// No description provided for @eventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get eventTitleHint;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationHint;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get reminderNone;

  /// No description provided for @reminder15m.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get reminder15m;

  /// No description provided for @reminder1h.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get reminder1h;

  /// No description provided for @reminder1d.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get reminder1d;

  /// No description provided for @reminder1w.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get reminder1w;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminder;

  /// No description provided for @remindBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind {label} before'**
  String remindBefore(String label);

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'in {label} · {time}'**
  String reminderBody(String label, String time);

  /// No description provided for @pinCountdown.
  ///
  /// In en, this message translates to:
  /// **'Pin countdown on Home'**
  String get pinCountdown;

  /// No description provided for @showCountdownOnHome.
  ///
  /// In en, this message translates to:
  /// **'Show countdown on Home'**
  String get showCountdownOnHome;

  /// No description provided for @deleteEvent.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get deleteEvent;

  /// No description provided for @deleteEventConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"? This can\'t be undone.'**
  String deleteEventConfirm(String title);

  /// No description provided for @eventDeleted.
  ///
  /// In en, this message translates to:
  /// **'Event deleted'**
  String get eventDeleted;

  /// No description provided for @deleteRepeatingEventConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\" and all of its repeats? There are no single-occurrence exceptions yet, so the whole series goes. This can\'t be undone.'**
  String deleteRepeatingEventConfirm(String title);

  /// No description provided for @eventEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get eventEnds;

  /// No description provided for @eventEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get eventEndDate;

  /// No description provided for @eventEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get eventEndTime;

  /// No description provided for @eventEndError.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get eventEndError;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatEveryTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get repeatEveryTwoWeeks;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @repeatUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get repeatUntil;

  /// No description provided for @repeatUntilDate.
  ///
  /// In en, this message translates to:
  /// **'Until date'**
  String get repeatUntilDate;

  /// No description provided for @repeatUntilError.
  ///
  /// In en, this message translates to:
  /// **'The until date is before the first occurrence.'**
  String get repeatUntilError;

  /// No description provided for @repeatSeriesNote.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to the whole series.'**
  String get repeatSeriesNote;

  /// No description provided for @repeatsUntil.
  ///
  /// In en, this message translates to:
  /// **'{rule} until {date}'**
  String repeatsUntil(String rule, String date);

  /// No description provided for @eventWhatsHappening.
  ///
  /// In en, this message translates to:
  /// **'What\'s happening?'**
  String get eventWhatsHappening;

  /// No description provided for @addEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get addEvent;

  /// No description provided for @eventChipDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventChipDate;

  /// No description provided for @eventChipTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get eventChipTime;

  /// No description provided for @eventChipMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventChipMore;

  /// No description provided for @eventMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventMoreTitle;

  /// No description provided for @eventPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get eventPinned;

  /// No description provided for @eventAudienceTogether.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get eventAudienceTogether;

  /// No description provided for @eventAudienceJustMe.
  ///
  /// In en, this message translates to:
  /// **'Just me'**
  String get eventAudienceJustMe;

  /// No description provided for @eventPersonalYou.
  ///
  /// In en, this message translates to:
  /// **'Just you'**
  String get eventPersonalYou;

  /// No description provided for @eventPersonalPartner.
  ///
  /// In en, this message translates to:
  /// **'Just {name}'**
  String eventPersonalPartner(String name);

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @thisWeekend.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get thisWeekend;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @eventStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get eventStarts;

  /// No description provided for @eventLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get eventLastDay;

  /// No description provided for @durationHalfHour.
  ///
  /// In en, this message translates to:
  /// **'30 min'**
  String get durationHalfHour;

  /// No description provided for @durationOneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get durationOneHour;

  /// No description provided for @durationTwoHours.
  ///
  /// In en, this message translates to:
  /// **'2 hours'**
  String get durationTwoHours;

  /// No description provided for @durationEvening.
  ///
  /// In en, this message translates to:
  /// **'All evening'**
  String get durationEvening;

  /// No description provided for @durationNoEnd.
  ///
  /// In en, this message translates to:
  /// **'No end'**
  String get durationNoEnd;

  /// No description provided for @repeatEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatEveryDay;

  /// No description provided for @repeatEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatEveryWeek;

  /// No description provided for @repeatEveryTwoWeeksPhrase.
  ///
  /// In en, this message translates to:
  /// **'Every 2 weeks'**
  String get repeatEveryTwoWeeksPhrase;

  /// No description provided for @repeatEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatEveryMonth;

  /// No description provided for @repeatEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatEveryYear;

  /// No description provided for @eventSummaryRepeat.
  ///
  /// In en, this message translates to:
  /// **'{rule} · from {when}'**
  String eventSummaryRepeat(String rule, String when);

  /// No description provided for @eventSummaryUntil.
  ///
  /// In en, this message translates to:
  /// **'{summary} · until {date}'**
  String eventSummaryUntil(String summary, String date);

  /// No description provided for @eventSummaryJoin.
  ///
  /// In en, this message translates to:
  /// **'{day} · {time}'**
  String eventSummaryJoin(String day, String time);

  /// No description provided for @eventSummaryRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String eventSummaryRange(String from, String to);

  /// No description provided for @eventWhenSemantics.
  ///
  /// In en, this message translates to:
  /// **'When: {summary}. Tap to change the date.'**
  String eventWhenSemantics(String summary);

  /// No description provided for @reminderChipValue.
  ///
  /// In en, this message translates to:
  /// **'{label} before'**
  String reminderChipValue(String label);

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarNothingThisDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned this day'**
  String get calendarNothingThisDay;

  /// No description provided for @calendarDayLabel.
  ///
  /// In en, this message translates to:
  /// **'{date}, {count, plural, =0{no events} =1{1 event} other{{count} events}}'**
  String calendarDayLabel(String date, int count);

  /// No description provided for @calendarDayHeader.
  ///
  /// In en, this message translates to:
  /// **'{date} · {count}'**
  String calendarDayHeader(String date, int count);

  /// No description provided for @pinnedDays.
  ///
  /// In en, this message translates to:
  /// **'PINNED · {days, plural, =0{Today} one{{days} day} other{{days} days}}'**
  String pinnedDays(int days);

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @homeActiveLists.
  ///
  /// In en, this message translates to:
  /// **'Active lists'**
  String get homeActiveLists;

  /// No description provided for @homeUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get homeUpcoming;

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get homeRecentActivity;

  /// No description provided for @homeSpentTogether.
  ///
  /// In en, this message translates to:
  /// **'Spent together in {month}'**
  String homeSpentTogether(String month);

  /// No description provided for @homeSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent in {month}'**
  String homeSpent(String month);

  /// No description provided for @homeInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Made for two'**
  String get homeInviteTitle;

  /// No description provided for @homeInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Invite your partner and share everything you have added here.'**
  String get homeInviteBody;

  /// No description provided for @homeInviteAction.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get homeInviteAction;

  /// No description provided for @homeInviteDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get homeInviteDismiss;

  /// No description provided for @homeExpenseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense} other{{count} expenses}}'**
  String homeExpenseCount(int count);

  /// No description provided for @activityAddedItem.
  ///
  /// In en, this message translates to:
  /// **'{name} added {item} to {list}'**
  String activityAddedItem(String name, String item, String list);

  /// No description provided for @activityAddedItems.
  ///
  /// In en, this message translates to:
  /// **'{name} added {count} items to {list}'**
  String activityAddedItems(String name, int count, String list);

  /// No description provided for @activityCheckedItem.
  ///
  /// In en, this message translates to:
  /// **'{name} ticked {item} in {list}'**
  String activityCheckedItem(String name, String item, String list);

  /// No description provided for @activityCheckedItems.
  ///
  /// In en, this message translates to:
  /// **'{name} ticked {count} items in {list}'**
  String activityCheckedItems(String name, int count, String list);

  /// No description provided for @checkedByCaption.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String checkedByCaption(String name);

  /// No description provided for @activityLoggedExpense.
  ///
  /// In en, this message translates to:
  /// **'{name} logged {amount}'**
  String activityLoggedExpense(String name, String amount);

  /// No description provided for @activityLoggedExpenseIn.
  ///
  /// In en, this message translates to:
  /// **'{name} logged {amount} · {category}'**
  String activityLoggedExpenseIn(String name, String amount, String category);

  /// No description provided for @activityAddedEvent.
  ///
  /// In en, this message translates to:
  /// **'{name} added {title} on {date}'**
  String activityAddedEvent(String name, String title, String date);

  /// No description provided for @partnerActive.
  ///
  /// In en, this message translates to:
  /// **'{name} active {ago}'**
  String partnerActive(String name, String ago);

  /// No description provided for @partnerJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined'**
  String partnerJoined(String name);

  /// No description provided for @partnerJoinedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Your partner joined'**
  String get partnerJoinedGeneric;

  /// Toast shown once on the remaining partner's phone when the other partner deleted their account; the shared space stays with them. {name} is the first name of the partner who left.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted their account. Your lists, money and dates are still here.'**
  String partnerDeletedAccount(String name);

  /// Same toast when the leaving partner's name is not known on this device.
  ///
  /// In en, this message translates to:
  /// **'Your partner deleted their account. Your lists, money and dates are still here.'**
  String get partnerDeletedAccountGeneric;

  /// No description provided for @pinHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin an event'**
  String get pinHintTitle;

  /// No description provided for @pinHintBody.
  ///
  /// In en, this message translates to:
  /// **'Pin a date on Calendar and it shows up here as a countdown.'**
  String get pinHintBody;

  /// No description provided for @openCalendar.
  ///
  /// In en, this message translates to:
  /// **'Open Calendar'**
  String get openCalendar;

  /// No description provided for @relativeJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get relativeJustNow;

  /// No description provided for @relativeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String relativeMinutesAgo(int count);

  /// No description provided for @relativeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String relativeHoursAgo(int count);

  /// No description provided for @relativeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get relativeYesterday;

  /// No description provided for @relativeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String relativeDaysAgo(int count);

  /// No description provided for @splashOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Retrying…'**
  String get splashOffline;

  /// No description provided for @splashRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get splashRetry;

  /// Days left on a countdown card, e.g. '12 d'.
  ///
  /// In en, this message translates to:
  /// **'{days} d'**
  String countdownDaysShort(int days);

  /// No description provided for @countdownTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get countdownTomorrow;

  /// No description provided for @pinnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedLabel;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncDone;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @budgetOptional.
  ///
  /// In en, this message translates to:
  /// **'Budget (optional)'**
  String get budgetOptional;

  /// No description provided for @budgetNone.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get budgetNone;

  /// No description provided for @budgetSet.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get budgetSet;

  /// No description provided for @budgetEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetEdit;

  /// No description provided for @budgetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get budgetRemove;

  /// No description provided for @budgetSpentSoFar.
  ///
  /// In en, this message translates to:
  /// **'Spent so far'**
  String get budgetSpentSoFar;

  /// No description provided for @budgetOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {budget}'**
  String budgetOf(String spent, String budget);

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetOverBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String budgetOverBy(String amount);

  /// No description provided for @budgetSemantics.
  ///
  /// In en, this message translates to:
  /// **'Budget {budget}. {spent} spent, {planned} planned. {status}'**
  String budgetSemantics(
    String budget,
    String spent,
    String planned,
    String status,
  );

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @swipeDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left to delete'**
  String get swipeDeleteHint;

  /// No description provided for @deleteItemConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get deleteItemConfirmTitle;

  /// No description provided for @deleteItemConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed for both of you.'**
  String get deleteItemConfirmBody;

  /// No description provided for @deleteConfirmBodySolo.
  ///
  /// In en, this message translates to:
  /// **'It will be removed.'**
  String get deleteConfirmBodySolo;

  /// No description provided for @itemSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get itemSaved;

  /// No description provided for @itemTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemTitleHint;

  /// No description provided for @itemNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes'**
  String get itemNotesHint;

  /// No description provided for @chipPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get chipPrice;

  /// No description provided for @chipPriceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove price'**
  String get chipPriceRemove;

  /// No description provided for @chipAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get chipAssignee;

  /// No description provided for @chipLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get chipLink;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueThisWeekend.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get dueThisWeekend;

  /// No description provided for @dueNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dueNextWeek;

  /// No description provided for @dueCalendar.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get dueCalendar;

  /// No description provided for @dueDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDateTitle;

  /// No description provided for @assigneeTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get assigneeTitle;

  /// No description provided for @linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your space'**
  String get onboardingTitle;

  /// No description provided for @onboardingShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Start a shopping list'**
  String get onboardingShoppingList;

  /// No description provided for @onboardingExpense.
  ///
  /// In en, this message translates to:
  /// **'Log a shared expense'**
  String get onboardingExpense;

  /// No description provided for @onboardingExpenseSolo.
  ///
  /// In en, this message translates to:
  /// **'Log an expense'**
  String get onboardingExpenseSolo;

  /// No description provided for @onboardingEvent.
  ///
  /// In en, this message translates to:
  /// **'Add a date to remember'**
  String get onboardingEvent;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkip;

  /// No description provided for @onboardingShoppingListName.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get onboardingShoppingListName;

  /// No description provided for @settingsCurrencyChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change currency to {code}?'**
  String settingsCurrencyChangeTitle(String code);

  /// No description provided for @settingsCurrencyChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Both of you will see amounts in {name}. Existing amounts are not converted.'**
  String settingsCurrencyChangeBody(String name);

  /// No description provided for @settingsCurrencyChangeBodySolo.
  ///
  /// In en, this message translates to:
  /// **'Amounts will show in {name}. Existing amounts are not converted.'**
  String settingsCurrencyChangeBodySolo(String name);

  /// No description provided for @settingsCurrencyChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settingsCurrencyChangeConfirm;

  /// No description provided for @settingsCurrencyOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect to the internet to change the currency.'**
  String get settingsCurrencyOffline;

  /// No description provided for @oftenAdded.
  ///
  /// In en, this message translates to:
  /// **'Often added'**
  String get oftenAdded;

  /// No description provided for @startShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get startShopping;

  /// No description provided for @shoppingProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String shoppingProgress(int done, int total);

  /// No description provided for @shoppingInCart.
  ///
  /// In en, this message translates to:
  /// **'In the cart'**
  String get shoppingInCart;

  /// No description provided for @shoppingAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get shoppingAllDone;

  /// No description provided for @shoppingAllDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Everything is in the cart.'**
  String get shoppingAllDoneBody;

  /// No description provided for @shoppingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get shoppingFinish;

  /// No description provided for @logAsExpense.
  ///
  /// In en, this message translates to:
  /// **'Log as expense'**
  String get logAsExpense;

  /// No description provided for @listExpenseNote.
  ///
  /// In en, this message translates to:
  /// **'{name} · {count, plural, =1{1 item} other{{count} items}}'**
  String listExpenseNote(String name, int count);

  /// No description provided for @expenseLogged.
  ///
  /// In en, this message translates to:
  /// **'Expense logged'**
  String get expenseLogged;

  /// No description provided for @clearTickedItems.
  ///
  /// In en, this message translates to:
  /// **'Clear ticked items'**
  String get clearTickedItems;

  /// No description provided for @itemsCleared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item removed} other{{count} items removed}}'**
  String itemsCleared(int count);

  /// No description provided for @shoppingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to buy'**
  String get shoppingEmpty;

  /// No description provided for @overviewEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending overview'**
  String get overviewEntryTitle;

  /// No description provided for @overviewEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'By category and who paid'**
  String get overviewEntrySubtitle;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get overviewTitle;

  /// No description provided for @overviewTotalCaption.
  ///
  /// In en, this message translates to:
  /// **'TOTAL SPENT'**
  String get overviewTotalCaption;

  /// No description provided for @overviewFirstMonth.
  ///
  /// In en, this message translates to:
  /// **'First month'**
  String get overviewFirstMonth;

  /// No description provided for @overviewLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than {month}'**
  String overviewLess(String amount, String month);

  /// No description provided for @overviewMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than {month}'**
  String overviewMore(String amount, String month);

  /// No description provided for @overviewSame.
  ///
  /// In en, this message translates to:
  /// **'Same as {month}'**
  String overviewSame(String month);

  /// No description provided for @overviewByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get overviewByCategory;

  /// No description provided for @overviewUncategorized.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get overviewUncategorized;

  /// No description provided for @overviewWhoPaid.
  ///
  /// In en, this message translates to:
  /// **'Who paid'**
  String get overviewWhoPaid;

  /// No description provided for @overviewYouPaid.
  ///
  /// In en, this message translates to:
  /// **'You paid {amount}'**
  String overviewYouPaid(String amount);

  /// No description provided for @overviewPartnerPaid.
  ///
  /// In en, this message translates to:
  /// **'{name} paid {amount}'**
  String overviewPartnerPaid(String name, String amount);

  /// No description provided for @overviewSharedPaid.
  ///
  /// In en, this message translates to:
  /// **'Shared {amount}'**
  String overviewSharedPaid(String amount);

  /// No description provided for @overviewDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily rhythm'**
  String get overviewDaily;

  /// No description provided for @overviewEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No spending in {month}'**
  String overviewEmptyTitle(String month);

  /// No description provided for @overviewEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add an expense and it shows up here.'**
  String get overviewEmptyBody;

  /// No description provided for @overviewPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get overviewPrevMonth;

  /// No description provided for @overviewNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get overviewNextMonth;

  /// No description provided for @overviewCategorySemantics.
  ///
  /// In en, this message translates to:
  /// **'{name} {percent} percent'**
  String overviewCategorySemantics(String name, int percent);

  /// No description provided for @overviewChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Spending by category: {summary}'**
  String overviewChartSemantics(String summary);

  /// No description provided for @overviewDailySemantics.
  ///
  /// In en, this message translates to:
  /// **'Daily spending, highest on day {day}'**
  String overviewDailySemantics(int day);

  /// No description provided for @shortcutAddToList.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get shortcutAddToList;

  /// No description provided for @shortcutLogExpense.
  ///
  /// In en, this message translates to:
  /// **'Log expense'**
  String get shortcutLogExpense;

  /// No description provided for @shortcutAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get shortcutAddEvent;

  /// No description provided for @shortcutStartShopping.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get shortcutStartShopping;

  /// No description provided for @deepLinkItemAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {item} to {list}'**
  String deepLinkItemAdded(String item, String list);

  /// No description provided for @widgetWhenToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get widgetWhenToday;

  /// No description provided for @widgetWhenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get widgetWhenTomorrow;

  /// No description provided for @widgetWhenInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{In {count} day} other{In {count} days}}'**
  String widgetWhenInDays(int count);

  /// No description provided for @widgetNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming dates'**
  String get widgetNoUpcoming;

  /// No description provided for @widgetNoUpcomingHint.
  ///
  /// In en, this message translates to:
  /// **'Plan something together.'**
  String get widgetNoUpcomingHint;

  /// No description provided for @widgetNoUpcomingHintSolo.
  ///
  /// In en, this message translates to:
  /// **'Add a date to see it here.'**
  String get widgetNoUpcomingHintSolo;

  /// No description provided for @widgetNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Not paired yet'**
  String get widgetNotPaired;

  /// No description provided for @widgetNoLists.
  ///
  /// In en, this message translates to:
  /// **'No lists yet'**
  String get widgetNoLists;

  /// No description provided for @widgetListDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to get'**
  String get widgetListDone;

  /// No description provided for @widgetMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String widgetMore(int count);

  /// No description provided for @pushPrimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Get a nudge when {name} adds something?'**
  String pushPrimerTitle(String name);

  /// No description provided for @pushPrimerTitleNoName.
  ///
  /// In en, this message translates to:
  /// **'Get a nudge when your partner adds something?'**
  String get pushPrimerTitleNoName;

  /// No description provided for @pushPrimerBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you about shared lists, expenses and plans. You pick what, and you can set quiet hours.'**
  String get pushPrimerBody;

  /// No description provided for @pushPrimerAccept.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get pushPrimerAccept;

  /// No description provided for @pushPrimerDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushPrimerDecline;

  /// No description provided for @pushToastOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pushToastOpen;

  /// No description provided for @settingsNotificationsSection.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get settingsNotificationsSection;

  /// No description provided for @notifEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifEnabled;

  /// No description provided for @notifLists.
  ///
  /// In en, this message translates to:
  /// **'List changes'**
  String get notifLists;

  /// No description provided for @notifExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get notifExpenses;

  /// No description provided for @notifCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get notifCalendar;

  /// No description provided for @notifQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notifQuietHours;

  /// No description provided for @notifQuietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get notifQuietFrom;

  /// No description provided for @notifQuietTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get notifQuietTo;

  /// No description provided for @notifQuietHint.
  ///
  /// In en, this message translates to:
  /// **'No notifications between these times.'**
  String get notifQuietHint;

  /// No description provided for @notifSystemOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Oboje in your phone\'s settings. You can allow them there whenever you like.'**
  String get notifSystemOff;

  /// No description provided for @plusHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'for both of you'**
  String get plusHeroSubtitle;

  /// No description provided for @plusHeroSubtitleSolo.
  ///
  /// In en, this message translates to:
  /// **'for you, and your partner when they join'**
  String get plusHeroSubtitleSolo;

  /// No description provided for @plusBadge.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get plusBadge;

  /// No description provided for @plusBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'What you get'**
  String get plusBenefitsTitle;

  /// No description provided for @plusBenefitPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos on items and receipts'**
  String get plusBenefitPhotos;

  /// No description provided for @plusBenefitBudgets.
  ///
  /// In en, this message translates to:
  /// **'List and category budgets'**
  String get plusBenefitBudgets;

  /// No description provided for @plusBenefitOverview.
  ///
  /// In en, this message translates to:
  /// **'Spending overview, trends and CSV export'**
  String get plusBenefitOverview;

  /// No description provided for @plusBenefitGoals.
  ///
  /// In en, this message translates to:
  /// **'More than one savings goal'**
  String get plusBenefitGoals;

  /// No description provided for @plusBenefitWidgets.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widgets'**
  String get plusBenefitWidgets;

  /// No description provided for @plusBenefitPhoneCalendars.
  ///
  /// In en, this message translates to:
  /// **'Two-way sync with your phone\'s calendar'**
  String get plusBenefitPhoneCalendars;

  /// No description provided for @plusBenefitAppIcons.
  ///
  /// In en, this message translates to:
  /// **'Alternative app icons'**
  String get plusBenefitAppIcons;

  /// No description provided for @plusPlanYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get plusPlanYearly;

  /// No description provided for @plusPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get plusPlanMonthly;

  /// No description provided for @plusSavePercent.
  ///
  /// In en, this message translates to:
  /// **'Save 37%'**
  String get plusSavePercent;

  /// No description provided for @plusPricePerYear.
  ///
  /// In en, this message translates to:
  /// **'{price}/year'**
  String plusPricePerYear(String price);

  /// No description provided for @plusPricePerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price}/month'**
  String plusPricePerMonth(String price);

  /// No description provided for @plusPlaceholderYearlyPrice.
  ///
  /// In en, this message translates to:
  /// **'€29.99'**
  String get plusPlaceholderYearlyPrice;

  /// No description provided for @plusPlaceholderMonthlyPrice.
  ///
  /// In en, this message translates to:
  /// **'€3.99'**
  String get plusPlaceholderMonthlyPrice;

  /// No description provided for @plusStartTrial.
  ///
  /// In en, this message translates to:
  /// **'Start 7-day free trial'**
  String get plusStartTrial;

  /// No description provided for @plusComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get plusComingSoon;

  /// No description provided for @plusRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get plusRestore;

  /// No description provided for @plusSmallPrint.
  ///
  /// In en, this message translates to:
  /// **'The subscription renews automatically until you cancel it. You can cancel any time in the App Store or Google Play settings.'**
  String get plusSmallPrint;

  /// No description provided for @plusTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get plusTerms;

  /// No description provided for @plusPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get plusPrivacy;

  /// No description provided for @plusReassurance.
  ///
  /// In en, this message translates to:
  /// **'One subscription covers both partners'**
  String get plusReassurance;

  /// No description provided for @plusReassuranceSolo.
  ///
  /// In en, this message translates to:
  /// **'When your partner joins, Plus covers them too'**
  String get plusReassuranceSolo;

  /// No description provided for @plusNoticeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not available yet.'**
  String get plusNoticeUnavailable;

  /// No description provided for @plusNoticeRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get plusNoticeRestored;

  /// No description provided for @plusNoticeNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore.'**
  String get plusNoticeNothingToRestore;

  /// No description provided for @plusNoticeFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get plusNoticeFailed;

  /// No description provided for @plusSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get plusSubscribe;

  /// No description provided for @plusNoticeNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get plusNoticeNetwork;

  /// No description provided for @plusNoticeNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Purchases are not allowed on this device or account.'**
  String get plusNoticeNotAllowed;

  /// No description provided for @plusNoticePending.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is waiting for approval.'**
  String get plusNoticePending;

  /// No description provided for @plusSettingsActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String plusSettingsActiveUntil(String date);

  /// No description provided for @plusSettingsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get plusSettingsFree;

  /// No description provided for @plusGoalLockedHint.
  ///
  /// In en, this message translates to:
  /// **'A second savings goal is part of Oboje Plus'**
  String get plusGoalLockedHint;

  /// No description provided for @widgetLocked.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Oboje Plus'**
  String get widgetLocked;

  /// Heading of the monthly spending limit card on the Money tab.
  ///
  /// In en, this message translates to:
  /// **'This month\'s budget'**
  String get monthlyBudgetTitle;

  /// Empty-state prompt on the monthly budget card when no monthly spending limit is set.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit'**
  String get monthlyBudgetEmptyPrompt;

  /// Title of the bottom sheet for setting or editing the couple's monthly spending limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyBudgetSheetTitle;

  /// Button label in the monthly limit sheet to remove the existing monthly spending limit.
  ///
  /// In en, this message translates to:
  /// **'Remove limit'**
  String get monthlyBudgetRemove;

  /// Secondary label next to the amount spent showing the monthly limit, e.g. 'of €1.000,00'.
  ///
  /// In en, this message translates to:
  /// **'of {limit}'**
  String monthlyBudgetOfLimit(String limit);

  /// Remaining amount shown on the monthly budget card when within the limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String monthlyBudgetLeft(String amount);

  /// Overage shown on the monthly budget card when spending exceeds the limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String monthlyBudgetOver(String amount);

  /// Days remaining in the current calendar month, including today.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String monthlyBudgetDaysLeft(int count);

  /// Soft daily spending hint shown on the monthly budget card when money remains.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} a day'**
  String monthlyBudgetPerDay(String amount);

  /// Live budget line under the amount in the add-expense sheet before an amount is entered.
  ///
  /// In en, this message translates to:
  /// **'{amount} left this month'**
  String monthlyBudgetLeftThisMonth(String amount);

  /// Live budget line under the amount in the add-expense sheet showing what remains after the typed expense.
  ///
  /// In en, this message translates to:
  /// **'{amount} left after this'**
  String monthlyBudgetLeftAfterThis(String amount);

  /// Live budget line under the amount in the add-expense sheet when spending exceeds the monthly limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the limit'**
  String monthlyBudgetOverTheLimit(String amount);

  /// Error message shown in the monthly limit sheet when the device is offline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Connect to the internet to update the monthly limit.'**
  String get monthlyBudgetOffline;

  /// Accessibility summary for the monthly budget card.
  ///
  /// In en, this message translates to:
  /// **'This month\'s budget: {spent} spent of {limit}, {status}'**
  String monthlyBudgetSemantics(String spent, String limit, String status);

  /// Settings section caption for app info such as What's new.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get settingsAboutSection;

  /// Row label in Settings and title of the release notes history screen.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewTitle;

  /// Title of the bottom sheet shown after updating the app.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in {version}'**
  String whatsNewSheetTitle(String version);

  /// Primary dismiss button on the What's new sheet.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get whatsNewGotIt;

  /// Heading for a release card on the What's new history screen.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String whatsNewVersionLabel(String version);

  /// Release 1.1.0 highlight title for CalendarSync.
  ///
  /// In en, this message translates to:
  /// **'Sync with your phone\'s calendar'**
  String get whatsNew110CalendarSyncTitle;

  /// Release 1.1.0 highlight body for CalendarSync.
  ///
  /// In en, this message translates to:
  /// **'Shared events go to the calendar you pick, and changes you make there come back to Oboje.'**
  String get whatsNew110CalendarSyncBody;

  /// Release 1.1.0 highlight title for MoneyTools.
  ///
  /// In en, this message translates to:
  /// **'Smarter money'**
  String get whatsNew110MoneyToolsTitle;

  /// Release 1.1.0 highlight body for MoneyTools.
  ///
  /// In en, this message translates to:
  /// **'Budgets per category with alerts at 80% and 100%, trends across months, and CSV export.'**
  String get whatsNew110MoneyToolsBody;

  /// Release 1.1.0 highlight title for ReceiptArchive.
  ///
  /// In en, this message translates to:
  /// **'Receipt archive'**
  String get whatsNew110ReceiptArchiveTitle;

  /// Release 1.1.0 highlight body for ReceiptArchive.
  ///
  /// In en, this message translates to:
  /// **'Every receipt in one place, plus warranty dates with a reminder a month before they end.'**
  String get whatsNew110ReceiptArchiveBody;

  /// Release 1.1.0 highlight title for monthly spending limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending limit'**
  String get whatsNew110BudgetTitle;

  /// Release 1.1.0 highlight description for monthly spending limit.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit in Money and see what\'s left as you add expenses.'**
  String get whatsNew110BudgetBody;

  /// Release 1.1.0 highlight title for receipt scanning.
  ///
  /// In en, this message translates to:
  /// **'Scan receipts'**
  String get whatsNew110ReceiptTitle;

  /// Release 1.1.0 highlight description for receipt scanning.
  ///
  /// In en, this message translates to:
  /// **'Photograph a receipt to fill in the total and date — the photo stays with the expense.'**
  String get whatsNew110ReceiptBody;

  /// Release 1.1.0 highlight title for scanning handwritten shopping lists.
  ///
  /// In en, this message translates to:
  /// **'Scan a shopping list'**
  String get whatsNew110ScanListTitle;

  /// Release 1.1.0 highlight description for scanning handwritten shopping lists.
  ///
  /// In en, this message translates to:
  /// **'Photograph a handwritten list and its items are added straight to yours.'**
  String get whatsNew110ScanListBody;

  /// Release 1.1.0 highlight title for home-screen calendar widgets.
  ///
  /// In en, this message translates to:
  /// **'Calendar widgets'**
  String get whatsNew110CalendarWidgetsTitle;

  /// Release 1.1.0 highlight description for home-screen calendar widgets.
  ///
  /// In en, this message translates to:
  /// **'Your next date on a small widget, or the week ahead on a bigger one.'**
  String get whatsNew110CalendarWidgetsBody;

  /// Release 1.1.0 highlight title for the Sunday weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in'**
  String get whatsNew110WeeklyCheckInTitle;

  /// Release 1.1.0 highlight description for the Sunday weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'A short look at your shared week, every Sunday.'**
  String get whatsNew110WeeklyCheckInBody;

  /// Release 1.1.0 highlight title for little thank-yous and monthly recap.
  ///
  /// In en, this message translates to:
  /// **'Thank-yous & monthly recap'**
  String get whatsNew110MomentsTitle;

  /// Release 1.1.0 highlight description for little thank-yous and monthly recap.
  ///
  /// In en, this message translates to:
  /// **'Send a quick thank-you and see what you got done together in a monthly recap.'**
  String get whatsNew110MomentsBody;

  /// Release 1.1.0 highlight title for calendar date and countdown fixes.
  ///
  /// In en, this message translates to:
  /// **'Calendar fixes'**
  String get whatsNew110CalendarFixesTitle;

  /// Release 1.1.0 highlight description for calendar date and countdown fixes.
  ///
  /// In en, this message translates to:
  /// **'Events keep the date you picked, and countdowns are right.'**
  String get whatsNew110CalendarFixesBody;

  /// Empty-state headline on the Upcoming calendar home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get widgetNothingPlanned;

  /// Action hint on the empty Upcoming calendar home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get widgetAddDateHint;

  /// Small thumbs-up button that sends the partner a thank-you.
  ///
  /// In en, this message translates to:
  /// **'Thanks'**
  String get thanksAction;

  /// The thank-you button after it was tapped.
  ///
  /// In en, this message translates to:
  /// **'Thanked'**
  String get thanksDone;

  /// Home activity line: the partner thanked you for something (a list name, an event title or an expense). First name first.
  ///
  /// In en, this message translates to:
  /// **'{name} thanked you for {what}'**
  String activityThankedYou(String name, String what);

  /// Home activity line: the partner thanked you (no detail).
  ///
  /// In en, this message translates to:
  /// **'{name} thanked you'**
  String activityThankedYouPlain(String name);

  /// Notification setting: pushes when the partner says thanks.
  ///
  /// In en, this message translates to:
  /// **'Thank-yous'**
  String get notifThanks;

  /// Title of the monthly recap card and screen for a couple. {month} is the full month name.
  ///
  /// In en, this message translates to:
  /// **'Your {month} together'**
  String recapTitleTogether(String month);

  /// Title of the monthly recap card and screen for someone on their own.
  ///
  /// In en, this message translates to:
  /// **'Your {month}'**
  String recapTitleSolo(String month);

  /// Subtitle of the recap card on Home (couple).
  ///
  /// In en, this message translates to:
  /// **'See how it went'**
  String get recapCardSubtitle;

  /// Subtitle of the recap card on Home (solo).
  ///
  /// In en, this message translates to:
  /// **'See how it went'**
  String get recapCardSubtitleSolo;

  /// Accessibility label of the button that hides the recap card.
  ///
  /// In en, this message translates to:
  /// **'Hide recap'**
  String get recapDismiss;

  /// Intro slide of the recap (couple).
  ///
  /// In en, this message translates to:
  /// **'Here is what the two of you got done.'**
  String get recapIntroBody;

  /// Intro slide of the recap (solo).
  ///
  /// In en, this message translates to:
  /// **'A look back, just for you.'**
  String get recapIntroBodySolo;

  /// Caption under the big number of calendar events in the month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{date on your calendar} other{dates on your calendar}}'**
  String recapDatesLabel(int count);

  /// Caption under the big number of list items ticked off in the month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{item ticked off} other{items ticked off}}'**
  String recapTickedLabel(int count);

  /// Caption under the big number of lists completed in the month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{list completed} other{lists completed}}'**
  String recapListsLabel(int count);

  /// Caption under the month's total shared spending (couple).
  ///
  /// In en, this message translates to:
  /// **'spent together'**
  String get recapSpentTogether;

  /// Caption under the month's total spending (solo).
  ///
  /// In en, this message translates to:
  /// **'spent'**
  String get recapSpent;

  /// Heading above the top spending categories.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get recapWhereItWent;

  /// Spending compared with the month before: less. {percent} is a whole number without the percent sign.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than the month before'**
  String recapChangeLess(int percent);

  /// Spending compared with the month before: more.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than the month before'**
  String recapChangeMore(int percent);

  /// Spending about the same as the month before.
  ///
  /// In en, this message translates to:
  /// **'About the same as the month before'**
  String get recapChangeSame;

  /// Savings goal progress line, e.g. Holiday is at 62%.
  ///
  /// In en, this message translates to:
  /// **'{name} is at {percent}%'**
  String recapGoalAt(String name, int percent);

  /// How much went into the goal during the month.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved over the month'**
  String recapGoalSaved(String amount);

  /// A savings goal was reached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached: {name}'**
  String recapGoalReached(String name);

  /// Caption under the big number of thank-yous exchanged in the month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{thank-you exchanged} other{thank-yous exchanged}}'**
  String recapThanksLabel(int count);

  /// Highlight: the busiest week. {range} is a day range like 9–15 Nov.
  ///
  /// In en, this message translates to:
  /// **'Your busiest week was {range}'**
  String recapHighlightBusiestWeek(String range);

  /// Highlight: the list with the most items ticked off.
  ///
  /// In en, this message translates to:
  /// **'Most ticked off: {name} ({count, plural, =1{1 item} other{{count} items}})'**
  String recapHighlightTopList(String name, int count);

  /// Label for the signed-in user next to their own count in the recap.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get recapYou;

  /// Button on the last recap slide.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get recapDone;

  /// Title of the sheet that celebrates a reached savings goal.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get goalCelebrationTitle;

  /// Body of the goal celebration for a couple.
  ///
  /// In en, this message translates to:
  /// **'You reached {name} together.'**
  String goalCelebrationBody(String name);

  /// Body of the goal celebration for someone on their own.
  ///
  /// In en, this message translates to:
  /// **'You reached {name}.'**
  String goalCelebrationBodySolo(String name);

  /// Dismiss button of the goal celebration.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get goalCelebrationButton;

  /// Title of the Home card offered on Sunday and Monday that opens the weekly check-in, for a couple.
  ///
  /// In en, this message translates to:
  /// **'Your shared week'**
  String get checkinCardTitle;

  /// Title of the Home card that opens the weekly check-in, for someone using the app on their own.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get checkinCardTitleSolo;

  /// Body of the Home card that opens the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'Look back at the week and ahead to the next. It takes two minutes.'**
  String get checkinCardBody;

  /// Button on the Home card that starts the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get checkinCardAction;

  /// Button in the weekly check-in that skips ahead to the last page.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get checkinSkip;

  /// Shown in the weekly check-in when the week could not be put together.
  ///
  /// In en, this message translates to:
  /// **'Could not put your week together. Try again in a moment.'**
  String get checkinLoadError;

  /// Small heading above the savings goals page of the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get checkinSectionGoals;

  /// Headline of the first page of the weekly check-in, for a couple.
  ///
  /// In en, this message translates to:
  /// **'Here is your shared week'**
  String get checkinWeekHeadline;

  /// Headline of the first page of the weekly check-in, for someone on their own.
  ///
  /// In en, this message translates to:
  /// **'Here is your week'**
  String get checkinWeekHeadlineSolo;

  /// Number of calendar events that happened in the past week.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}} on the calendar'**
  String checkinEvents(int count);

  /// Shown after a short list of titles when there are more, e.g. +2 more.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String checkinMore(int count);

  /// Number of list items ticked off in the past week.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item ticked off} other{{count} items ticked off}}'**
  String checkinTicked(int count);

  /// Who ticked off how many items: the user first, then the partner by first name.
  ///
  /// In en, this message translates to:
  /// **'You: {me} · {name}: {partner}'**
  String checkinTickedSplit(int me, int partner, String name);

  /// Number of new list items added in the past week.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new item added} other{{count} new items added}}'**
  String checkinAdded(int count);

  /// Total spent in the past week.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent this week'**
  String checkinMoneyHeadline(String amount);

  /// How many expenses the weekly total is made of.
  ///
  /// In en, this message translates to:
  /// **'across {count, plural, =1{1 expense} other{{count} expenses}}'**
  String checkinMoneyExpenses(int count);

  /// The category with the most spending in the past week.
  ///
  /// In en, this message translates to:
  /// **'Biggest category: {category} ({amount})'**
  String checkinMoneyTop(String category, String amount);

  /// Position against the monthly spending limit while money is left; month is the full month name.
  ///
  /// In en, this message translates to:
  /// **'{amount} left for the rest of {month}, ≈ {perDay} a day'**
  String checkinBudgetLeft(String amount, String month, String perDay);

  /// Position against the monthly spending limit when too little is left for a daily figure.
  ///
  /// In en, this message translates to:
  /// **'{amount} left for the rest of {month}'**
  String checkinBudgetLeftOnly(String amount, String month);

  /// Shown when spending is above the monthly limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} over your limit for {month}'**
  String checkinBudgetOver(String amount, String month);

  /// Shown when spending is exactly at the monthly limit.
  ///
  /// In en, this message translates to:
  /// **'Your limit for {month} is used up'**
  String checkinBudgetUsedUp(String month);

  /// Headline of the savings goals page of the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'How your goals are doing'**
  String get checkinGoalsHeadline;

  /// Signed amount a savings goal moved in the past week, e.g. +€20,00.
  ///
  /// In en, this message translates to:
  /// **'{amount} this week'**
  String checkinGoalDelta(String amount);

  /// How far along a savings goal is.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the way there'**
  String checkinGoalProgress(int percent);

  /// A savings goal that has reached its target.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get checkinGoalReached;

  /// A savings goal that reached its target during the past week.
  ///
  /// In en, this message translates to:
  /// **'Goal reached this week'**
  String get checkinGoalCrossed;

  /// Headline of the next-week page of the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'A look at the week ahead'**
  String get checkinAheadHeadline;

  /// Label above next week’s calendar events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get checkinAheadEvents;

  /// Label above next week’s recurring payments.
  ///
  /// In en, this message translates to:
  /// **'Payments due'**
  String get checkinAheadPayments;

  /// Label above next week’s list items that have a due date.
  ///
  /// In en, this message translates to:
  /// **'Items due'**
  String get checkinAheadItems;

  /// Title of the weekly check-in page shown when almost nothing happened.
  ///
  /// In en, this message translates to:
  /// **'A quiet week'**
  String get checkinQuietTitle;

  /// Friendly line shown instead of zeros when almost nothing happened.
  ///
  /// In en, this message translates to:
  /// **'Not much to report, and that is perfectly fine. Enjoy the calm.'**
  String get checkinQuietBody;

  /// Title of the last page of the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get checkinDoneTitle;

  /// Closing line of the weekly check-in.
  ///
  /// In en, this message translates to:
  /// **'See you next Sunday.'**
  String get checkinDoneBody;

  /// Title of the Sunday notification that opens the weekly check-in, for a couple.
  ///
  /// In en, this message translates to:
  /// **'Your shared week is ready'**
  String get checkinNotificationTitle;

  /// Title of the Sunday notification that opens the weekly check-in, for someone on their own.
  ///
  /// In en, this message translates to:
  /// **'Your week is ready'**
  String get checkinNotificationTitleSolo;

  /// Body of the Sunday weekly check-in notification.
  ///
  /// In en, this message translates to:
  /// **'Take two minutes to look back and ahead.'**
  String get checkinNotificationBody;

  /// Settings switch for the Sunday 19:00 weekly check-in reminder.
  ///
  /// In en, this message translates to:
  /// **'Weekly check-in on Sundays'**
  String get notifWeeklyCheckin;

  /// Paywall benefit row for scanning receipts and shopping lists from a photo.
  ///
  /// In en, this message translates to:
  /// **'Scan receipts and shopping lists'**
  String get plusBenefitScan;

  /// Paywall benefit row for the receipt archive and warranty reminders.
  ///
  /// In en, this message translates to:
  /// **'Receipt archive and warranty reminders'**
  String get plusBenefitReceipts;

  /// Button in the add-expense sheet (and the title of the camera or library chooser) that reads a receipt photo.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceiptAction;

  /// Button inside a list (and the title of the camera or library chooser) that reads a photo of a paper list.
  ///
  /// In en, this message translates to:
  /// **'Scan a list'**
  String get scanListAction;

  /// Shown while a photo is being read on the device.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get scanReading;

  /// Hint after a receipt scan filled in both the amount and the date.
  ///
  /// In en, this message translates to:
  /// **'Amount and date filled in from your receipt. Please check them before saving.'**
  String get scanReceiptFilledBoth;

  /// Hint after a receipt scan filled in the amount only.
  ///
  /// In en, this message translates to:
  /// **'Amount filled in from your receipt. Please check it before saving.'**
  String get scanReceiptFilledAmount;

  /// Hint when a receipt scan could not find the total; the photo is still attached as the receipt.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find the total on this receipt. Type it in; the photo stays with the expense.'**
  String get scanReceiptNoTotal;

  /// Message when a list photo contained no readable items.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any items in this photo. Try a clearer one.'**
  String get scanListNoItems;

  /// Title of the sheet that lists the items found in a photo of a paper list.
  ///
  /// In en, this message translates to:
  /// **'Items found'**
  String get scanListReviewTitle;

  /// Explains that the found items can be edited or unticked before adding.
  ///
  /// In en, this message translates to:
  /// **'Edit or untick anything you don\'t need.'**
  String get scanListReviewHint;

  /// Button that adds the ticked scanned items to the list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item} other{Add {count} items}}'**
  String scanListAddItems(int count);

  /// Asked under a receipt or list scan result, next to a thumbs up and a thumbs down.
  ///
  /// In en, this message translates to:
  /// **'Did the scan get it right?'**
  String get scanFeedbackQuestion;

  /// Replaces the scan question after the user tapped a thumb.
  ///
  /// In en, this message translates to:
  /// **'Thanks for letting us know!'**
  String get scanFeedbackThanks;

  /// Tooltip and screen reader label of the thumbs up under a scan result.
  ///
  /// In en, this message translates to:
  /// **'Yes, it got it right'**
  String get scanFeedbackGood;

  /// Tooltip and screen reader label of the thumbs down under a scan result.
  ///
  /// In en, this message translates to:
  /// **'No, it got it wrong'**
  String get scanFeedbackBad;

  /// Link after rating a scan that opens a sheet for an optional comment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get scanFeedbackAddComment;

  /// Same link once a comment was sent: opens it again to change it.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get scanFeedbackEditComment;

  /// Title of the sheet for an optional comment on a scan result.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get scanFeedbackCommentTitle;

  /// Placeholder of the comment field on a scan result, with examples of what helps.
  ///
  /// In en, this message translates to:
  /// **'What was right or wrong? The shop, handwriting, language…'**
  String get scanFeedbackCommentHint;

  /// Button that sends the comment on a scan result.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get scanFeedbackSend;

  /// SnackBar shown when an expense was saved but attaching one of its receipt photos failed.
  ///
  /// In en, this message translates to:
  /// **'Saved, but the receipt photo couldn\'t be attached.'**
  String get receiptAttachFailed;

  /// SnackBar shown when a receipt photo cannot be downloaded, for example offline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this photo. Check your connection and try again.'**
  String get receiptPhotoLoadFailed;

  /// Title of the receipt archive screen and tooltip for the entry buttons.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get receiptsTitle;

  /// Placeholder text in the receipt archive's local search field.
  ///
  /// In en, this message translates to:
  /// **'Search receipts'**
  String get receiptsSearchHint;

  /// Month filter chip label when no specific month is selected.
  ///
  /// In en, this message translates to:
  /// **'All months'**
  String get receiptsAllMonths;

  /// Title of the bottom sheet for picking a month in the receipt archive.
  ///
  /// In en, this message translates to:
  /// **'Filter by month'**
  String get receiptsMonthPickerTitle;

  /// Empty-state headline when no expense has an attached receipt photo.
  ///
  /// In en, this message translates to:
  /// **'No receipts yet'**
  String get receiptsEmptyTitle;

  /// Empty-state explanation of where receipt photos come from.
  ///
  /// In en, this message translates to:
  /// **'Photos you attach to expenses or capture by scanning a receipt will show up here.'**
  String get receiptsEmptyBody;

  /// Empty-state headline when active search or filters match no receipts.
  ///
  /// In en, this message translates to:
  /// **'No matching receipts'**
  String get receiptsFilteredEmptyTitle;

  /// Empty-state body when active search or filters match no receipts.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or filters.'**
  String get receiptsFilteredEmptyBody;

  /// Button that resets the receipt archive's search and filter chips.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get receiptsClearFilters;

  /// Action in the full-screen receipt viewer bottom bar to open the linked expense.
  ///
  /// In en, this message translates to:
  /// **'Open expense'**
  String get receiptsOpenExpense;

  /// Section title for the warranties strip at the top of the receipt archive.
  ///
  /// In en, this message translates to:
  /// **'Warranties'**
  String get warrantiesTitle;

  /// Row in the warranties strip that opens the full warranties list.
  ///
  /// In en, this message translates to:
  /// **'All warranties ({count})'**
  String allWarrantiesRow(int count);

  /// Title of the sheet showing every active and expired warranty.
  ///
  /// In en, this message translates to:
  /// **'All warranties'**
  String get allWarrantiesTitle;

  /// Section header for active warranties in the All warranties list.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get warrantiesActiveSection;

  /// Section header for expired warranties at the bottom of the All warranties list.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get warrantiesExpiredSection;

  /// Status label for a warranty whose end date is today.
  ///
  /// In en, this message translates to:
  /// **'Ends today'**
  String get warrantyEndsToday;

  /// Remaining calendar days until a warranty expires.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String warrantyDaysLeft(int count);

  /// Whole months until a warranty expires, shown instead of days when more than about 60 days remain.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month left} other{{count} months left}}'**
  String warrantyMonthsLeft(int count);

  /// Whole years until a warranty expires, shown instead of months from 24 months on.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year left} other{{count} years left}}'**
  String warrantyYearsLeft(int count);

  /// Status label for a warranty whose end date has passed.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get warrantyExpired;

  /// Chip label in the add/edit expense sheet when no warranty is set.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warrantyChip;

  /// Chip label and subtitle showing the localized end date of an expense's warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty until {date}'**
  String warrantyUntil(String date);

  /// Title of the bottom sheet for setting or clearing an expense's warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warrantyPickerTitle;

  /// Warranty duration preset adding 1 year to the expense date.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get warrantyPreset1Year;

  /// Warranty duration preset adding 2 years to the expense date.
  ///
  /// In en, this message translates to:
  /// **'2 years'**
  String get warrantyPreset2Years;

  /// Warranty duration preset adding 3 years to the expense date.
  ///
  /// In en, this message translates to:
  /// **'3 years'**
  String get warrantyPreset3Years;

  /// Option in the warranty picker to choose a custom end date.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get warrantyPickDate;

  /// Option in the warranty picker to clear an existing warranty.
  ///
  /// In en, this message translates to:
  /// **'Remove warranty'**
  String get warrantyRemove;

  /// Title of the local notification reminding the user of an expiring warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty ending soon'**
  String get warrantyNotificationTitle;

  /// Body of the local notification reminding the user of an expiring warranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty for {title} ends on {date}'**
  String warrantyNotificationBody(String title, String date);

  /// Action in the category row sheet to rename the category.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get categoryActionRename;

  /// Action in the category row sheet to set a monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Set monthly budget'**
  String get categoryActionSetBudget;

  /// Action in the category row sheet when the category already has a monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Edit monthly budget'**
  String get categoryActionEditBudget;

  /// Action in the category row sheet to delete the category.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get categoryActionDelete;

  /// Title of the sheet to set or edit a category's monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Budget for {category}'**
  String categoryBudgetSheetTitle(String category);

  /// Button to clear a category's monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get categoryBudgetRemove;

  /// Title of the category budgets card on the Money tab and link in the monthly limit sheet.
  ///
  /// In en, this message translates to:
  /// **'Category budgets'**
  String get categoryBudgetsTitle;

  /// Link on the category budgets card that opens the Categories screen.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get categoryBudgetsSeeAll;

  /// Live budget preview in the add-expense sheet when the chosen category has a budget and no amount is typed yet.
  ///
  /// In en, this message translates to:
  /// **'{category}: {amount} left this month'**
  String categoryBudgetPreviewLeft(String category, String amount);

  /// Live budget preview in the add-expense sheet showing how much of the category budget remains after this expense.
  ///
  /// In en, this message translates to:
  /// **'{category}: {amount} left after this'**
  String categoryBudgetPreviewLeftAfter(String category, String amount);

  /// Live budget preview in the add-expense sheet when this expense puts the category over its budget.
  ///
  /// In en, this message translates to:
  /// **'{category}: {amount} over'**
  String categoryBudgetPreviewOver(String category, String amount);

  /// Title of the local notification when a category reaches 80% or 100% of its monthly budget.
  ///
  /// In en, this message translates to:
  /// **'Budget alert'**
  String get categoryBudgetAlertTitle;

  /// Body of the local notification when a category reaches 80% of its monthly budget.
  ///
  /// In en, this message translates to:
  /// **'{category}: 80% of this month\'s budget used'**
  String categoryBudgetAlert80(String category);

  /// Body of the local notification when a category reaches or exceeds 100% of its monthly budget.
  ///
  /// In en, this message translates to:
  /// **'{category}: 100% of this month\'s budget reached'**
  String categoryBudgetAlert100(String category);

  /// Settings switch for local category budget threshold alerts (80% and 100%).
  ///
  /// In en, this message translates to:
  /// **'Budget alerts'**
  String get notifBudgetAlerts;

  /// Section header for the multi-month spending trends chart on the spending overview screen.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get trendsTitle;

  /// Segmented control option for a 6-month trends range.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get trendsRange6;

  /// Segmented control option for a 12-month trends range.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get trendsRange12;

  /// Filter chip showing all categories in the trends chart.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get trendsAllCategories;

  /// Caption below the trends chart when the shown month is above the range average.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than your {months}-month average'**
  String trendsMoreThanAverage(String amount, int months);

  /// Caption below the trends chart when the shown month is below the range average.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than your {months}-month average'**
  String trendsLessThanAverage(String amount, int months);

  /// Caption below the trends chart when the shown month equals the range average.
  ///
  /// In en, this message translates to:
  /// **'Right on your {months}-month average'**
  String trendsSameAsAverage(int months);

  /// Compact label for the dashed average line in the trends chart.
  ///
  /// In en, this message translates to:
  /// **'Avg {amount}'**
  String trendsAverageLabel(String amount);

  /// Caption shown in the trends card when there are no expenses in the chosen range.
  ///
  /// In en, this message translates to:
  /// **'No spending in the last {months} months'**
  String trendsEmptyCaption(int months);

  /// Screen reader label for one month bar in the trends chart.
  ///
  /// In en, this message translates to:
  /// **'{month}: {amount}'**
  String trendsBarSemantics(String month, String amount);

  /// Tooltip and sheet title for exporting transactions as CSV.
  ///
  /// In en, this message translates to:
  /// **'Export transactions'**
  String get exportTransactionsAction;

  /// CSV export range option for the current calendar month.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get exportRangeThisMonth;

  /// CSV export range option for the last three calendar months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get exportRangeLast3Months;

  /// CSV export range option for the current calendar year.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get exportRangeThisYear;

  /// CSV export range option for all recorded transactions.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get exportRangeEverything;

  /// SnackBar shown when CSV export fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the export file. Try again.'**
  String get exportFailed;

  /// CSV column header for transaction date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get csvColDate;

  /// CSV column header for transaction type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get csvColType;

  /// CSV column header for category name.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get csvColCategory;

  /// CSV column header for transaction title or note.
  ///
  /// In en, this message translates to:
  /// **'Title / Note'**
  String get csvColNote;

  /// CSV column header for transaction amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get csvColAmount;

  /// CSV column header for currency code.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get csvColCurrency;

  /// CSV column header for who paid.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get csvColPaidBy;

  /// CSV column header for fund name.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get csvColFund;

  /// CSV column header for whether a receipt is attached.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get csvColReceipt;

  /// CSV column header for warranty end date.
  ///
  /// In en, this message translates to:
  /// **'Warranty until'**
  String get csvColWarrantyUntil;

  /// CSV value for an expense transaction.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get csvTypeExpense;

  /// CSV value for an income transaction.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get csvTypeIncome;

  /// CSV value for a deposit into a fund.
  ///
  /// In en, this message translates to:
  /// **'Fund deposit'**
  String get csvTypeFundDeposit;

  /// CSV value for a withdrawal from a fund.
  ///
  /// In en, this message translates to:
  /// **'Fund withdrawal'**
  String get csvTypeFundWithdrawal;

  /// CSV value when a receipt is attached.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get csvYes;

  /// CSV value when no receipt is attached.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get csvNo;

  /// Caption below the trends chart when only one month of the range has spending, so there is nothing to compare with yet.
  ///
  /// In en, this message translates to:
  /// **'Your trend fills in as the months go by'**
  String get trendsTooNewCaption;

  /// Caption under the 'New calendar' option when the phone has a Google account: a new calendar can't live in Google, so Google Calendar won't show it.
  ///
  /// In en, this message translates to:
  /// **'Not shown in Google Calendar. To see Oboje\'s events there, pick a Google calendar below.'**
  String get phoneExportNewCalendarNotGoogle;

  /// Settings notice while Oboje's events go to a calendar outside the phone's Google account (e.g. the 'Oboje' calendar in iCloud). {name} is that calendar's name.
  ///
  /// In en, this message translates to:
  /// **'Oboje\'s events go to “{name}”, which Google Calendar doesn\'t show. Use a Google calendar to see them there too.'**
  String phoneExportNotInGoogle(String name);

  /// Button under phoneExportNotInGoogle: opens the calendar picker with the Google calendar selected.
  ///
  /// In en, this message translates to:
  /// **'Use a Google calendar'**
  String get phoneExportMoveToGoogle;

  /// Tooltip of the sync button in the Calendar tab's header.
  ///
  /// In en, this message translates to:
  /// **'Sync with your calendar'**
  String get calendarSyncTooltip;

  /// Title of the sheet the Calendar tab's sync button opens (phone calendar settings).
  ///
  /// In en, this message translates to:
  /// **'Calendar sync'**
  String get calendarSyncSheetTitle;

  /// Caption at the top of the calendar sync sheet.
  ///
  /// In en, this message translates to:
  /// **'Show your phone\'s calendars in Oboje, and add Oboje\'s events to Google, iCloud or another calendar on this phone. Changes made there come back to Oboje.'**
  String get calendarSyncSheetHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'hr',
    'it',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hr':
      return AppLocalizationsHr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
