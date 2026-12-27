/// Every product signal the app sends to Pulse, in one place so the names
/// on the dashboard stay stable. Dot-separated `area.action`.
///
/// Pulse also sends its own automatic signals: `pulse.session_started`,
/// `pulse.new_install`, `pulse.app_updated`, `pulse.app_backgrounded`,
/// `pulse.screen_view` (from the router) and `pulse.deep_link`.
abstract final class AnalyticsEvent {
  /// Once per install, on the first launch: where the install came from
  /// (Play install referrer). Props `source` (`instagram` | `tiktok` |
  /// `youtube` | `website` | `organic` | `other` | `unknown`; always `unknown` on iOS)
  /// and, when the store link had them, `medium` and `campaign` (short
  /// tokens). The same source is then added as `installSource` to the
  /// signals in `Analytics.sourceTagged`.
  static const String installAttributed = 'install.attributed';

  // Auth: props `method` (apple | google | email), `mode` (sign_in | sign_up).
  /// "Sign in" on the welcome screen opened the sign-in choices.
  static const String authOptionsOpened = 'auth.options_opened';
  static const String authStarted = 'auth.started';
  static const String authSucceeded = 'auth.succeeded';
  static const String authCancelled = 'auth.cancelled';
  static const String authFailed = 'auth.failed';
  static const String authPasswordResetRequested = 'auth.password_reset';
  static const String authSignedOut = 'auth.signed_out';
  static const String accountDeleted = 'account.deleted';

  /// The name (and optional photo) step after the first sign-in.
  static const String profileCompleted = 'profile.completed';

  /// First-run onboarding choice: prop `choice` (shoppingList | expense |
  /// event | skipped).
  static const String onboardingChoice = 'onboarding.choice';

  /// Once per app run, when the session settles: prop `state`
  /// (ready | invite | setting_up | needs_profile | guest_data | signed_out
  /// | offline), plus `plus`, `solo` (no partner yet) and `guest` (no
  /// account) when ready.
  static const String sessionResolved = 'session.resolved';

  /// A new solo space was created for a user who had none (first launch
  /// after the profile, or after leaving a partner).
  static const String soloStarted = 'solo.started';

  // Guest space (Oboje without an account).
  static const String guestStarted = 'guest.started';

  /// A guest was asked to create an account: prop `source`
  /// (`invite` | `plus` | `settings`).
  static const String guestAccountPrompted = 'guest.account_prompted';

  /// A guest signed in: props `account` (`new` | `existing`) and `data`
  /// (`brought` | `left` | `none`).
  static const String guestConverted = 'guest.converted';

  /// A guest deleted their data from the phone.
  static const String guestErased = 'guest.erased';

  // Pairing.
  /// The invite was shared: a solo user inviting their partner.
  static const String pairingCodeShared = 'pairing.code_shared';
  static const String pairingJoinFailed = 'pairing.join_failed';

  /// Prop `role`: inviter (their code was entered, seen when the partner
  /// joins the shared code) | joiner (entered a code; prop `brought_data`).
  static const String pairingConnected = 'pairing.connected';
  static const String partnerDisconnected = 'partner.disconnected';

  // Lists.
  static const String listCreated = 'list.created';
  static const String listTemplateUsed = 'list.template_used';
  static const String listRenamed = 'list.renamed';
  static const String listDeleted = 'list.deleted';
  static const String listBudgetSet = 'list.budget_set';
  static const String listsReordered = 'lists.reordered';
  static const String itemAdded = 'item.added';
  static const String itemChecked = 'item.checked';
  static const String itemPurchased = 'item.purchased';
  static const String itemUpdated = 'item.updated';
  static const String itemDeleted = 'item.deleted';
  static const String itemsReordered = 'items.reordered';
  static const String photoAttached = 'photo.attached';

  // Money.
  static const String transactionAdded = 'transaction.added';
  static const String transactionUpdated = 'transaction.updated';
  static const String transactionDeleted = 'transaction.deleted';
  static const String fundCreated = 'fund.created';
  static const String fundUpdated = 'fund.updated';
  static const String fundDeleted = 'fund.deleted';
  static const String recurringCreated = 'recurring.created';
  static const String recurringUpdated = 'recurring.updated';
  static const String recurringToggled = 'recurring.toggled';
  static const String recurringDeleted = 'recurring.deleted';
  static const String categoryCreated = 'category.created';
  static const String categoryRenamed = 'category.renamed';
  static const String categoryDeleted = 'category.deleted';

  // Calendar.
  static const String eventCreated = 'event.created';
  static const String eventUpdated = 'event.updated';
  static const String eventDeleted = 'event.deleted';
  static const String eventPinned = 'event.pinned';
  static const String deviceCalendarToggled = 'device_calendar.toggled';

  // Oboje Plus: prop `feature` (the gated feature, or `none` for a general
  // open), `product`, `outcome` (a `PurchaseOutcome` name).
  static const String paywallViewed = 'plus.paywall_viewed';
  static const String purchaseStarted = 'plus.purchase_started';
  static const String purchaseResult = 'plus.purchase_result';
  static const String restoreResult = 'plus.restore_result';

  // Notifications.
  /// The push primer sheet on Home: prop `accepted`.
  static const String pushPrimerAnswered = 'notifications.primer_answered';
  static const String notificationsToggled = 'notifications.toggled';
  static const String notificationCategoryToggled =
      'notifications.category_toggled';
  static const String notificationOpened = 'notification.opened';

  /// A home screen quick action, `oboje://` link (also widgets) or
  /// notification link that ran an in-app action: props `source`, `action`.
  static const String appActionUsed = 'app_action.used';

  // Settings.
  static const String themeChanged = 'settings.theme_changed';
  static const String languageChanged = 'settings.language_changed';
  static const String hapticsToggled = 'settings.haptics_toggled';
  static const String currencyChanged = 'settings.currency_changed';

  /// "What's new" sheet (auto after update) or history screen (Settings):
  /// props `version`, `source` (`auto` | `settings`).
  static const String whatsNewViewed = 'whats_new.viewed';

  // Scanning (1.1).
  /// A photo was picked and on-device recognition started: props `kind`
  /// (`receipt` | `list`), `source` (`camera` | `gallery`).
  static const String scanStarted = 'scan.started';

  /// On-device recognition finished: props `kind` (`receipt` | `list`),
  /// `outcome` (`found` | `partial` | `none` | `failed` for receipts;
  /// `found` | `none` | `failed` for lists), plus `items` bucket
  /// (`1` | `2-5` | `6-15` | `16+`) for lists when `found`.
  static const String scanFinished = 'scan.finished';

  /// A scanned result was saved: prop `kind` (`receipt` | `list`), plus
  /// `amountEdited` and `dateEdited` for receipts, or `items` bucket and
  /// `edited` for lists.
  static const String scanApplied = 'scan.applied';

  /// The user rated a scan result with a thumb: props `kind`
  /// (`receipt` | `list`), `rating` (`up` | `down`), `outcome` (as in
  /// [scanFinished]). Sent when a thumb is tapped (again if it is changed).
  /// The optional comment goes only to the `scan_feedback` table.
  static const String scanRated = 'scan.rated';

  // Monthly budget (1.1).
  /// The monthly spending limit was saved or cleared: prop `action`
  /// (`set` | `changed` | `cleared`).
  static const String budgetMonthlySet = 'budget.monthly_set';

  /// Once per calendar month per device when spending first exceeds the
  /// monthly limit. No amounts.
  static const String budgetMonthlyExceeded = 'budget.monthly_exceeded';

  // Weekly check-in (1.1).
  /// Once per check-in week per device when the Home card is first shown.
  static const String checkinCardShown = 'checkin.card_shown';

  /// The weekly check-in screen was opened: prop `source`
  /// (`card` | `notification`).
  static const String checkinOpened = 'checkin.opened';

  /// The user reached the last page of the weekly check-in.
  static const String checkinCompleted = 'checkin.completed';

  /// The Home weekly check-in card was dismissed.
  static const String checkinDismissed = 'checkin.dismissed';

  /// The Sunday check-in reminder switch in Settings changed: prop `on` (bool).
  static const String checkinReminderToggled = 'checkin.reminder_toggled';

  // Thanks (1.1).
  /// A thank-you was saved: prop `target` (`ThanksKind` name: `listItems` |
  /// `transaction` | `event`).
  static const String thanksSent = 'thanks.sent';

  // Monthly recap (1.1).
  /// The monthly recap screen was opened: prop `source` (`card`).
  static const String recapOpened = 'recap.opened';

  /// The user reached the last slide of the monthly recap.
  static const String recapCompleted = 'recap.completed';

  // Goal celebration (1.1).
  /// A reached savings goal celebration sheet was shown on this device.
  static const String goalCelebrated = 'goal.celebrated';

  // Store rating (1.1).
  /// The app asked the system for a store rating: prop `moment`
  /// (`shopping_finished` | `goal_reached`). The
  /// system may still show nothing.
  static const String reviewRequested = 'review.requested';

  // Widgets (1.1).
  /// At most once per calendar day per device: counts of installed Oboje
  /// home-screen widgets (`nextDate`, `upcoming`, `shopping`, `quickExpense`,
  /// and `total`).
  static const String widgetsInstalled = 'widgets.installed';

  // Category budgets (1.1 Plus).
  /// A category's monthly budget was saved or removed: prop `action`
  /// (`set` | `changed` | `cleared`).
  static const String budgetCategorySet = 'budget.category_set';

  /// A category budget alert was shown on this device: prop `threshold`
  /// (`80` | `100`).
  static const String budgetCategoryAlert = 'budget.category_alert';

  // Spending trends (1.1 Plus).
  /// The trends chart was shown (once per overview visit): prop `range`
  /// (`6` | `12`).
  static const String trendsViewed = 'trends.viewed';

  /// The trends chart was narrowed to one category, or back to all: prop
  /// `scope` (`category` | `all`).
  static const String trendsFiltered = 'trends.filtered';

  /// A month bar was tapped to open that month.
  static const String trendsMonthTapped = 'trends.month_tapped';

  // CSV export (1.1 Plus).
  /// The export sheet's range was confirmed: prop `range` (`month` |
  /// `quarter` | `year` | `all`).
  static const String exportStarted = 'export.started';

  /// The export ended: props `range`, `rows` bucket (`0` | `1-10` |
  /// `11-100` | `101+`) and `outcome` (`shared` | `cancelled` | `failed`).
  static const String exportFinished = 'export.finished';

  // Receipt archive and warranties (1.1 Plus).
  /// The receipt archive was opened: prop `source` (`money` | `overview` |
  /// `notification`).
  static const String receiptsOpened = 'receipts.opened';

  /// A filter changed in the archive: prop `by` (`category` | `month`).
  static const String receiptsFiltered = 'receipts.filtered';

  /// A receipt photo was opened full screen.
  static const String receiptsPhotoOpened = 'receipts.photo_opened';

  /// "Open expense" was tapped from the archive or its photo viewer.
  static const String receiptsExpenseOpened = 'receipts.expense_opened';

  /// A warranty end date was saved on an expense: prop `preset` (`1y` |
  /// `2y` | `3y` | `custom`).
  static const String warrantySet = 'warranty.set';

  /// A warranty was removed from an expense.
  static const String warrantyCleared = 'warranty.cleared';

  /// A warranty reminder notification was tapped.
  static const String warrantyReminderOpened = 'warranty.reminder_opened';

  // Phone calendar sync (1.1 Plus).
  /// "Add Oboje events to my calendar" was switched: prop `on` (bool).
  static const String phoneCalendarExportToggled =
      'phone_calendar.export_toggled';

  /// A target calendar was chosen: props `kind` (`new` | `existing`) and
  /// `account` (`icloud` | `google` | `local` | `exchange` | `other`).
  static const String phoneCalendarTargetChosen =
      'phone_calendar.target_chosen';

  /// Oboje changed the phone calendar (at most once an hour per device, only
  /// when something changed): props `created`, `updated`, `deleted` as
  /// buckets (`0` | `1-5` | `6-20` | `21+`).
  static const String phoneCalendarPushed = 'phone_calendar.pushed';

  /// Changes made in the phone calendar were brought into Oboje: props
  /// `edits` and `deletes` as buckets.
  static const String phoneCalendarPulled = 'phone_calendar.pulled';

  /// The sync paused itself: prop `reason` (`calendar_missing` |
  /// `mass_delete` | `permission`).
  static const String phoneCalendarPaused = 'phone_calendar.paused';

  /// A phone calendar call failed: prop `stage` (`create` | `update` |
  /// `delete` | `read`).
  static const String phoneCalendarError = 'phone_calendar.error';

  // Review additions (1.1 Plus).
  /// The device switch for category budget alerts changed: prop `on`.
  static const String budgetAlertsToggled = 'budget.alerts_toggled';

  /// The trends range was switched: prop `range` (`6` | `12`).
  static const String trendsRangeChanged = 'trends.range_changed';

  /// The receipt archive's search was used (once per visit).
  static const String receiptsSearched = 'receipts.searched';

  /// A paused phone calendar sync was turned back on.
  static const String phoneCalendarResumed = 'phone_calendar.resumed';

  /// "Undo" on a deletion that came from the phone calendar.
  static const String phoneCalendarDeleteUndone =
      'phone_calendar.delete_undone';
}
