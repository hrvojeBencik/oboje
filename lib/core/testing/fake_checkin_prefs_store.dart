import 'package:injectable/injectable.dart';

import '../prefs/checkin_prefs_store.dart';

/// In-memory [CheckinPrefsStore] for [Environment.test]; `prod` uses
/// `FileCheckinPrefsStore`, whose `path_provider` call has no handler under
/// plain `flutter_test`.
@LazySingleton(as: CheckinPrefsStore, env: [Environment.test])
class FakeCheckinPrefsStore extends MemoryCheckinPrefsStore {}
