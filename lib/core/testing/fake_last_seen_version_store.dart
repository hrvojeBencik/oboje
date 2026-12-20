import 'package:injectable/injectable.dart';

import '../prefs/last_seen_version_store.dart';

/// In-memory [LastSeenVersionStore] for [Environment.test]; `prod` uses
/// `FileLastSeenVersionStore`, whose `path_provider` call has no handler under
/// plain `flutter_test`.
@LazySingleton(as: LastSeenVersionStore, env: [Environment.test])
class FakeLastSeenVersionStore extends MemoryLastSeenVersionStore {}
