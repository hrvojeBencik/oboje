import 'package:injectable/injectable.dart';

import '../../features/checkin/domain/checkin_week.dart';
import '../prefs/checkin_prefs_store.dart';

/// In-memory [CheckinPrefsStore] for [Environment.test]; `prod` uses
/// `FileCheckinPrefsStore`, whose `path_provider` call has no handler under
/// plain `flutter_test`.
///
/// Starts with this week's check-in already done, so the Home card stays
/// hidden on Sundays and Mondays too: otherwise every Home widget test
/// sees a different screen on those two days and fails. Tests of the card
/// pass their own `MemoryCheckinPrefsStore`.
@LazySingleton(as: CheckinPrefsStore, env: [Environment.test])
class FakeCheckinPrefsStore extends MemoryCheckinPrefsStore {
  FakeCheckinPrefsStore() {
    doneWeek = CheckinWeek.reviewing(DateTime.now()).key;
  }
}
