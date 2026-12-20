import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/notification_prefs.dart';
import '../domain/notification_prefs_repository.dart';

/// [NotificationPrefsRepository] on Supabase (`notification_prefs`, one row
/// per user, row-level security: own row only).
@LazySingleton(as: NotificationPrefsRepository, env: [Environment.prod])
class SupabaseNotificationPrefsRepository
    implements NotificationPrefsRepository {
  SupabaseNotificationPrefsRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  @override
  Future<NotificationPrefs> load() async {
    final Map<String, dynamic>? row = await _client
        .from('notification_prefs')
        .select()
        .eq('user_id', _uid)
        .maybeSingle();
    if (row == null) return const NotificationPrefs();
    return NotificationPrefs(
      enabled: row['enabled'] as bool? ?? true,
      lists: row['lists'] as bool? ?? true,
      expenses: row['expenses'] as bool? ?? true,
      calendar: row['calendar'] as bool? ?? true,
      thanks: row['thanks'] as bool? ?? true,
      quietStartMinutes: NotificationPrefs.parseTime(
        row['quiet_start'] as String? ?? '22:00',
      ),
      quietEndMinutes: NotificationPrefs.parseTime(
        row['quiet_end'] as String? ?? '07:00',
      ),
    );
  }

  @override
  Future<void> save(NotificationPrefs prefs) async {
    // Upsert on the primary key: only the columns sent are written, so the
    // stored `tz` survives.
    await _client.from('notification_prefs').upsert(<String, dynamic>{
      'user_id': _uid,
      'enabled': prefs.enabled,
      'lists': prefs.lists,
      'expenses': prefs.expenses,
      'calendar': prefs.calendar,
      'thanks': prefs.thanks,
      // Settling up is gone since 1.1: never switch its push back on.
      'settle': false,
      'quiet_start': NotificationPrefs.formatTime(prefs.quietStartMinutes),
      'quiet_end': NotificationPrefs.formatTime(prefs.quietEndMinutes),
    }, onConflict: 'user_id');
  }

  @override
  Future<void> turnOffSettlePush() async {
    await _client.from('notification_prefs').upsert(<String, dynamic>{
      'user_id': _uid,
      'settle': false,
    }, onConflict: 'user_id');
  }

  @override
  Future<void> saveTimeZone(String offset) async {
    await _client.from('notification_prefs').upsert(<String, dynamic>{
      'user_id': _uid,
      'tz': offset,
    }, onConflict: 'user_id');
  }
}
