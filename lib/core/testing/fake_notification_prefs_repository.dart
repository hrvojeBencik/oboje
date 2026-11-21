import 'package:injectable/injectable.dart';

import '../../features/push/domain/notification_prefs.dart';
import '../../features/push/domain/notification_prefs_repository.dart';

/// In-memory [NotificationPrefsRepository] for [Environment.test]; `prod`
/// uses `SupabaseNotificationPrefsRepository`.
@LazySingleton(as: NotificationPrefsRepository, env: [Environment.test])
class FakeNotificationPrefsRepository implements NotificationPrefsRepository {
  NotificationPrefs stored = const NotificationPrefs();
  String? timeZone;
  bool settlePushOff = false;
  int saveCount = 0;

  /// When set, [save] throws it (simulates being offline).
  Object? failSaveWith;

  @override
  Future<NotificationPrefs> load() async => stored;

  @override
  Future<void> save(NotificationPrefs prefs) async {
    if (failSaveWith != null) throw failSaveWith!;
    saveCount++;
    stored = prefs;
  }

  @override
  Future<void> saveTimeZone(String offset) async => timeZone = offset;

  @override
  Future<void> turnOffSettlePush() async => settlePushOff = true;
}
