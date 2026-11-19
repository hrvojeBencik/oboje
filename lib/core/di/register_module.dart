import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../db/app_database.dart';
import '../router/app_router.dart';
import '../router/root_navigator.dart';
import '../../features/widgets/data/home_widget_writer.dart';
import '../util/clock.dart';

/// Provides third-party and framework instances that cannot carry
/// injectable annotations themselves.
@module
abstract class RegisterModule {
  @lazySingleton
  Clock get clock => SystemClock();

  @lazySingleton
  HomeWidgetWriter get homeWidgetWriter => HomeWidgetWriter();

  /// A method (not a getter) so injectable injects [rootNavigator] as it
  /// would a constructor parameter — see the "register module" section of
  /// the injectable README.
  @lazySingleton
  AppRouter router(RootNavigator rootNavigator) =>
      AppRouter(navigatorKey: rootNavigator.navigatorKey);

  // The on-disk file name predates the Oboje rename. Do not change it without
  // migrating: a new name opens an empty database and strands the local data
  // (including unsynced outbox rows) of every installed device.
  @LazySingleton(env: [Environment.prod])
  AppDatabase get db => AppDatabase(driftDatabase(name: 'twogether'));

  /// In-memory, same-isolate database for [Environment.test]: the disk-backed
  /// `db` above resolves its file path via `path_provider`, a platform
  /// channel call that a widget test run through `SessionNavigator` /
  /// `SessionCubit` (no `Supabase.initialize`, no platform embedding) has no
  /// handler for and hangs on indefinitely rather than failing fast.
  @LazySingleton(env: [Environment.test])
  AppDatabase get testDb => AppDatabase.forTesting();

  /// Resolved lazily so `Supabase.instance.client` is never touched unless
  /// something actually depends on [SupabaseClient] (it is not constructed
  /// in tests, which never call `Supabase.initialize`).
  @lazySingleton
  SupabaseClient get supabase => Supabase.instance.client;
}
