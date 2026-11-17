import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/notifications/notification_tap_router.dart';
import 'core/haptics/haptics_cubit.dart';
import 'core/theme/theme_mode_cubit.dart';
import 'features/session/presentation/bloc/session_cubit.dart';

/// TEMPORARY: Sentry setup verification (see the block in [_runApp]).
const bool _sentryTestError = bool.fromEnvironment('SENTRY_TEST_ERROR');

Future<void> main() async {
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
  await getIt<HapticsCubit>().load();
  getIt<SessionCubit>().start();
  // Subscribed before `runApp` so a cold-start notification tap's replayed
  // payload (`NotificationGateway.taps`) is never missed — see
  // `NotificationTapRouter`'s doc for how it still reaches the router once
  // the first frame attaches `RootNavigator.navigatorKey`.
  getIt<NotificationTapRouter>().start();
  const Widget app = TwogetherApp();
  runApp(wrap ? SentryWidget(child: app) : app);

  // TEMPORARY: Sentry setup verification
  if (_sentryTestError) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(seconds: 3), () {
        // Thrown from a frame callback so it reaches Sentry through the
        // normal FlutterError.onError hook, not a direct capture call.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          throw StateError(
            'Sentry test error ${DateTime.now().millisecondsSinceEpoch}',
          );
        });
        WidgetsBinding.instance.scheduleFrame();
      });
    });
  }
}
