import 'package:injectable/injectable.dart';

import '../prefs/hint_store.dart';

/// In-memory [HintStore] for [Environment.test]; `prod` uses
/// `FileHintStore`, whose `path_provider` call has no handler under plain
/// `flutter_test`.
@LazySingleton(as: HintStore, env: [Environment.test])
class FakeHintStore extends MemoryHintStore {}
