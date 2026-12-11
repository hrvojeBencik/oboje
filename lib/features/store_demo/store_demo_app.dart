import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../app.dart';
import '../../core/db/app_database.dart';
import '../../core/db/converters.dart' show PartnershipStatus;
import '../../core/di/injection.dart';
import '../../core/haptics/haptics_cubit.dart';
import '../../core/l10n/locale_cubit.dart';
import '../../core/testing/fake_auth_repository.dart';
import '../../core/testing/fake_partnership_repository.dart';
import '../../core/testing/fake_profile_repository.dart';
import '../../core/theme/theme_mode_cubit.dart';
import '../auth/domain/entities/auth_user.dart';
import '../auth/domain/repositories/auth_repository.dart';
import '../pairing/domain/entities/partnership.dart';
import '../pairing/domain/repositories/partnership_repository.dart';
import '../profile/domain/entities/profile.dart';
import '../profile/domain/repositories/profile_repository.dart';
import '../session/presentation/bloc/session_cubit.dart';
import 'store_demo.dart';
import 'demo_strings/demo_strings.dart';
import 'store_demo_di.dart';
import 'store_demo_ids.dart';
import 'store_demo_launcher.dart';
import 'store_demo_screen.dart';
import 'store_demo_seeder.dart';

/// The demo's whole start-up, called from `main()` only when
/// [StoreDemo.enabled]: in-memory graph, seeded data, a signed-in and
/// paired Ana, then the normal app. Skips Supabase, Sentry, notifications,
/// quick actions, deep links and the home-screen widgets.
Future<void> runStoreDemoApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await configureStoreDemoDependencies();

  final DateTime now = DateTime.now();
  await StoreDemoSeeder(getIt<AppDatabase>())
      .seed(now: now, languageCode: StoreDemo.contentLanguage());
  signInStoreDemoUser(now);

  await getIt<ThemeModeCubit>().load();
  await getIt<LocaleCubit>().load();
  if (StoreDemo.forceLocale.isNotEmpty) {
    await getIt<LocaleCubit>().select(Locale(StoreDemo.forceLocale));
  }
  await getIt<HapticsCubit>().load();
  getIt<SessionCubit>().start();
  runApp(const ObojeApp());

  final StoreDemoScreen? screen = StoreDemoScreen.parse(StoreDemo.screen);
  if (screen != null) unawaited(launchStoreDemoScreen(screen));
}

/// Gives the fake auth, profile and partnership repositories the seeded
/// couple, so `SessionCubit` lands on Home. Needs [configureStoreDemoDependencies].
void signInStoreDemoUser(DateTime now) {
  (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
    const Profile(
      userId: StoreDemoIds.ana,
      displayName: 'Ana',
      currentPartnershipId: StoreDemoIds.partnership,
    ),
  );
  (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
    Partnership(
      id: StoreDemoIds.partnership,
      user1Id: StoreDemoIds.ana,
      user2Id: StoreDemoIds.luka,
      inviteCode: 'DEMO42',
      inviteExpiresAt: now.add(const Duration(days: 1)).toUtc(),
      status: PartnershipStatus.active,
      currency: demoStringsFor(StoreDemo.contentLanguage()).currency,
      connectedAt: now.subtract(const Duration(days: 120)).toUtc(),
      plusUntil: StoreDemo.plus
          ? now.add(const Duration(days: 365)).toUtc()
          : null,
    ),
  );
  (getIt<AuthRepository>() as FakeAuthRepository).setUser(
    const AuthUser(
      id: StoreDemoIds.ana,
      email: 'ana@example.com',
      displayName: 'Ana',
    ),
  );
}
