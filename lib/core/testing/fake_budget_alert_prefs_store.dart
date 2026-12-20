import 'package:injectable/injectable.dart';

import '../prefs/budget_alert_prefs_store.dart';

/// In-memory [BudgetAlertPrefsStore] for [Environment.test]; `prod` uses
/// `FileBudgetAlertPrefsStore`, whose `path_provider` call has no handler
/// under plain `flutter_test`.
@LazySingleton(as: BudgetAlertPrefsStore, env: [Environment.test])
class FakeBudgetAlertPrefsStore extends MemoryBudgetAlertPrefsStore {}
