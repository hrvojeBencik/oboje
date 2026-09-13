import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/notifications/notification_tap_router.dart';
import 'features/session/presentation/bloc/session_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(
    AppConfig.isConfigured,
    'Run with --dart-define-from-file=env/dev.json',
  );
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
  getIt<SessionCubit>().start();
  // Subscribed before `runApp` so a cold-start notification tap's replayed
  // payload (`NotificationGateway.taps`) is never missed — see
  // `NotificationTapRouter`'s doc for how it still reaches the router once
  // the first frame attaches `RootNavigator.navigatorKey`.
  getIt<NotificationTapRouter>().start();
  runApp(const TwogetherApp());
}
