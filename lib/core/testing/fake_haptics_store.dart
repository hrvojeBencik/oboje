import 'package:injectable/injectable.dart';

import '../haptics/haptics_store.dart';

/// In-memory [HapticsStore] for [Environment.test].
@LazySingleton(as: HapticsStore, env: [Environment.test])
class FakeHapticsStore implements HapticsStore {
  bool saved = true;

  @override
  Future<bool> read() async => saved;

  @override
  Future<void> write({required bool enabled}) async => saved = enabled;
}
