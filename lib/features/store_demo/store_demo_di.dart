import 'package:injectable/injectable.dart';

import '../../core/di/injection.dart';
import '../../core/prefs/hint_store.dart';

/// A [HintStore] that has always "already shown" every one-time hint,
/// peek and onboarding, so screenshots never catch them.
class StoreDemoHintStore implements HintStore {
  @override
  Future<bool> claim(String key) async => false;

  @override
  Future<bool> isClaimed(String key) async => true;
}

/// Builds the dependency graph for the demo: the `test` environment, whose
/// registrations are the in-memory database, [FakeRemoteStore], and the
/// fake auth, profile and partnership repositories, so no Supabase client
/// is ever created (`SupabaseClient` is only registered for `prod`
/// consumers). Hints are switched off on top.
Future<void> configureStoreDemoDependencies() async {
  await configureDependencies(env: Environment.test);
  getIt.unregister<HintStore>();
  getIt.registerLazySingleton<HintStore>(StoreDemoHintStore.new);
}
