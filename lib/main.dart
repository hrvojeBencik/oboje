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

Future<void> main() async {
  if (AppConfig.sentryEnabled) {
    await SentryFlutter.init((options) {
      options.dsn = AppConfig.sentryDsn;
      options.environment = AppConfig.environment;
      options.tracesSampleRate = 0.2;
    }, appRunner: _runApp);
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
Future<void> _runApp() async {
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
  runApp(const TwogetherApp());
}
