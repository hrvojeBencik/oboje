/// Every product signal the app sends to Pulse, in one place so the names
/// on the dashboard stay stable. Dot-separated `area.action`.
///
/// Pulse also sends its own automatic signals: `pulse.session_started`,
/// `pulse.new_install`, `pulse.app_updated`, `pulse.app_backgrounded`,
/// `pulse.screen_view` (from the router) and `pulse.deep_link`.
abstract final class AnalyticsEvent {
  // Auth: props `method` (apple | google | email), `mode` (sign_in | sign_up).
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
  /// (ready | invite | setting_up | needs_profile | signed_out | offline),
  /// plus `plus` and `solo` (no partner yet) when ready.
  static const String sessionResolved = 'session.resolved';

  /// A new solo space was created for a user who had none (first launch
  /// after the profile, or after leaving a partner).
  static const String soloStarted = 'solo.started';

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

  // Widgets (1.1).
  /// At most once per calendar day per device: counts of installed Oboje
  /// home-screen widgets (`nextDate`, `upcoming`, `shopping`, `quickExpense`,
  /// and `total`).
  static const String widgetsInstalled = 'widgets.installed';
}
