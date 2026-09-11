import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../db/app_database.dart';
import '../router/app_router.dart';
import '../util/clock.dart';

/// Provides third-party and framework instances that cannot carry
/// injectable annotations themselves.
@module
abstract class RegisterModule {
  @lazySingleton
  Clock get clock => SystemClock();

  @lazySingleton
  AppRouter get router => AppRouter();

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
