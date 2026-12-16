import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/analytics/analytics.dart';
import 'core/analytics/session_analytics.dart';
import 'core/attribution/install_attribution.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/notifications/notification_tap_router.dart';
import 'core/sync/lifecycle_sync.dart';
import 'core/plus/purchase_service.dart';
import 'core/review/review_prompter.dart';
import 'core/plus/revenuecat_purchase_service.dart';
import 'core/haptics/haptics_cubit.dart';
import 'core/l10n/locale_cubit.dart';
import 'features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'features/calendar/presentation/phone_deletion_toasts.dart';
import 'features/calendar/data/reminder_scheduler.dart';
import 'core/theme/theme_mode_cubit.dart';
import 'features/checkin/data/weekly_checkin_scheduler.dart';
import 'features/finance/data/category_budget_watcher.dart';
import 'features/finance/data/export_transactions_service.dart';
import 'features/push/data/push_coordinator.dart';
import 'features/receipts/data/warranty_reminder_scheduler.dart';
import 'features/session/presentation/bloc/session_cubit.dart';
import 'features/shortcuts/data/deep_link_service.dart';
import 'features/shortcuts/data/quick_actions_service.dart';
import 'features/store_demo/store_demo.dart';
import 'features/store_demo/store_demo_app.dart';
import 'features/widgets/data/home_widget_sync_service.dart';

Future<void> main() async {
  // `STORE_DEMO` is a compile-time constant: without the flag this branch
  // and all of `features/store_demo` are dropped from the build.
  if (StoreDemo.enabled) {
    await runStoreDemoApp();
    return;
  }
  if (AppConfig.sentryEnabled) {
    await SentryFlutter.init((options) {
      options.dsn = AppConfig.sentryDsn;
      options.environment = AppConfig.environment;
      // `release` and `dist` are left to the SDK, which fills them from the
      // native package info as `<bundle id>@<version>+<build>` (for example
      // `dev.hrvojebencik.oboje@1.0.0+3`) and `<build>`. This is the form
      // Sentry recommends for Flutter, and it matches what
      // tool/build_store.sh passes to sentry_dart_plugin.

      // Full sampling outside production so every test run produces
      // traces; 10% in production to stay inside quota.
      const bool fullSampling = kDebugMode || AppConfig.environment != 'prod';
      options.tracesSampleRate = fullSampling ? 1.0 : 0.1;
      // Interaction transactions (taps) and time-to-initial-display are on
      // by default in the SDK; stated here so they stay on.
      options.enableUserInteractionTracing = true;
      options.enableUserInteractionBreadcrumbs = true;
      options.enableTimeToFullDisplayTracing = false;

      // No default PII (IP address, cookies, user details). The user is
      // limited to the Supabase user id, see `AppLogger.setUser`.
      options.sendDefaultPii = false;

      // Session Replay. PRIVACY: this app shows couples' shopping lists,
      // money amounts, names and calendar events, so the SDK's default
      // masking of all text and all images stays ON and nothing is
      // unmasked. Asset images are masked as well (off by default in the
      // SDK). The same privacy rules apply to error screenshots.
      options.replay.sessionSampleRate = fullSampling ? 1.0 : 0.1;
      options.replay.onErrorSampleRate = 1.0;
      options.privacy.maskAllText = true;
      options.privacy.maskAllImages = true;
      options.privacy.maskAssetImages = true;
      // Masked screenshot on error: allowed because the docs apply the
      // privacy rules above to screenshots too.
      options.attachScreenshot = true;
    }, appRunner: () => _runApp(wrap: true));
  } else {
    await _runApp();
  }
}

/// The app's real startup, shared by the Sentry-enabled and plain paths.
/// `SentryFlutter.init`'s `appRunner` already calls
/// `WidgetsFlutterBinding.ensureInitialized()` and installs
/// `FlutterError.onError` / `PlatformDispatcher.instance.onError` hooks
/// that forward to Sentry (and still rethrow to the console in debug), so
/// nothing extra is needed here when Sentry is enabled; when it isn't,
/// those hooks are simply never installed and errors go to the console as
/// before.
Future<void> _runApp({bool wrap = false}) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Product analytics (MightyS Pulse). Started first so it measures launch
  // time; not awaited, the SDK queues signals tracked while it starts.
  unawaited(Analytics.initialize());
  // Date symbols for every locale, so the calendar can read the device's
  // first weekday (`firstWeekdayOfDevice`).
  await initializeDateFormatting();
  assert(
    AppConfig.isConfigured,
    'Run with --dart-define-from-file=env/dev.json',
  );
  if (kDebugMode) {
    debugPrint(
      'AppConfig: sentryEnabled=${AppConfig.sentryEnabled} '
      'environment=${AppConfig.environment}',
    );
  }
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    // supabase_flutter 2.17 renamed anonKey to publishableKey; the env var
    // itself is still SUPABASE_ANON_KEY (see AppConfig / env/dev.json).
    publishableKey: AppConfig.supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );
  await configureDependencies();
  // Restored before the first frame so a saved Light/Dark choice never
  // flashes the system theme first.
  await getIt<ThemeModeCubit>().load();
  await getIt<LocaleCubit>().load();
  await getIt<HapticsCubit>().load();
  unawaited(getIt<ReviewPrompter>().recordFirstOpen());
  getIt<SessionCubit>().start();
  // Reads the store install referrer once per install (which social network
  // the install came from) before the session signal goes out, so it can
  // carry the source. Not awaited: the first launch's session signal may go
  // out untagged, `install.attributed` still records the source.
  unawaited(getIt<InstallAttribution>().start());
  getIt<SessionAnalytics>().start();
  // Connects the store (RevenueCat) and follows the session: log in/out and
  // the partnership attribute. Does nothing without a store (tests, web).
  final PurchaseService purchases = getIt<PurchaseService>();
  if (purchases is RevenueCatPurchaseService) purchases.start();
  // Subscribed before `runApp` so a cold-start notification tap's replayed
  // payload (`NotificationGateway.taps`) is never missed — see
  // `NotificationTapRouter`'s doc for how it still reaches the router once
  // the first frame attaches `RootNavigator.navigatorKey`.
  getIt<NotificationTapRouter>().start();
  // Registers this device for partner push once a user is paired (only if
  // the OS permission is already granted) and shows foreground messages as
  // a toast. Asks for nothing at startup: the permission prompt comes from
  // the primer on Home or the Settings switch.
  getIt<PushCoordinator>().start();
  // Home screen quick actions and `oboje://` links; both wait for the
  // session to be ready before acting. Started before `runApp` so a
  // cold-start tap or link is never missed.
  getIt<QuickActionsService>().start();
  getIt<DeepLinkService>().start();
  // Keeps the home-screen widgets' snapshot current (and clears it on
  // sign-out).
  getIt<HomeWidgetSyncService>().start();
  // Watches budgeted expense categories for 80% / 100% alerts on this device.
  getIt<CategoryBudgetWatcher>().start();
  // Cleans up any leftover CSV export files from a previous session.
  unawaited(getIt<ExportTransactionsService>().pruneTempExports());
  // "Add Oboje events to my calendar" (Settings > Phone calendars): keeps
  // the chosen phone calendar in step both ways while it is on. Asks for
  // nothing here.
  getIt<PhoneCalendarSyncService>().start();
  getIt<PhoneDeletionToasts>().start();
  // The Sunday 19:00 weekly check-in reminder: re-planned now, on every
  // resume and when the partnership changes. Asks for no permission here.
  final WeeklyCheckinScheduler checkin = getIt<WeeklyCheckinScheduler>();
  getIt<LifecycleSync>().addResumeHook(checkin.reschedule);
  checkin.start();
  // Local warranty-expiry reminders (Plus): re-planned on data/Plus/session
  // changes, on resume and on language change. Never asks for permission here.
  final WarrantyReminderScheduler warranty = getIt<WarrantyReminderScheduler>();
  getIt<LifecycleSync>().addResumeHook(warranty.reschedule);
  warranty.start();
  // Scheduled notifications carry their text: write them again in the new
  // language, after the frame that applies it.
  getIt<LocaleCubit>().stream.listen((_) async {
    await WidgetsBinding.instance.endOfFrame;
    await getIt<ReminderScheduler>().reschedule();
    await checkin.reschedule();
    await warranty.reschedule();
  });
  const Widget app = ObojeApp();
  runApp(wrap ? SentryWidget(child: app) : app);
}
