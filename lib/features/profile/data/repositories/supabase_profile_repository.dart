import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

/// [ProfileRepository] backed by Supabase: `profiles` realtime streams for
/// reads, [PartnershipDao.upsertProfile](../../../../core/db/daos/partnership_dao.dart)
/// for the local write in [updateDisplayName] (local-first: it enqueues an
/// outbox row the sync engine carries to Supabase), and
/// [PartnershipDao.applyRemoteProfile] for mirroring rows that come from
/// the server (own profile and partner's) into Drift so Home can read
/// names offline, without re-enqueueing them. `test` uses
/// `FakeProfileRepository` instead (see
/// `core/testing/fake_profile_repository.dart`).
@LazySingleton(as: ProfileRepository, env: [Environment.prod])
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client, this._db);

  final SupabaseClient _client;
  final AppDatabase _db;

  String get _uid => _client.auth.currentUser!.id;

  @override
  Stream<Profile?> watchMine() {
    return _client
        .from('profiles')
        .stream(primaryKey: <String>['user_id'])
        .eq('user_id', _uid)
        .map(
          (List<Map<String, dynamic>> rows) =>
              rows.isEmpty ? null : _mirror(rows.first),
        );
  }

  @override
  Future<Profile?> getMine() async {
    final Map<String, dynamic>? row = await _client
        .from('profiles')
        .select()
        .eq('user_id', _uid)
        .maybeSingle();
    return row == null ? null : _mirror(row);
  }

  @override
  Future<void> updateDisplayName(String name) async {
    await _db.partnershipDao.upsertProfile(
      ProfilesCompanion(
        userId: Value<String>(_uid),
        displayName: Value<String>(name),
        updatedAt: Value<DateTime>(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<Profile?> getPartner(String partnershipId) async {
    final Map<String, dynamic>? partnership = await _client
        .from('partnerships')
        .select()
        .eq('id', partnershipId)
        .maybeSingle();
    if (partnership == null) return null;
    final String? user1 = partnership['user1_id'] as String?;
    final String? user2 = partnership['user2_id'] as String?;
    final String? partnerId = user1 == _uid ? user2 : user1;
    if (partnerId == null) return null;
    final Map<String, dynamic>? row = await _client
        .from('profiles')
        .select()
        .eq('user_id', partnerId)
        .maybeSingle();
    return row == null ? null : _mirror(row);
  }

  Profile _fromJson(Map<String, dynamic> json) => Profile(
    userId: json['user_id']! as String,
    displayName: json['display_name']! as String,
    avatarUrl: json['avatar_url'] as String?,
    currentPartnershipId: json['current_partnership_id'] as String?,
  );

  Profile _mirror(Map<String, dynamic> json) {
    final DateTime updatedAt = DateTime.parse(json['updated_at']! as String)
        .toUtc();
    unawaited(
      _db.partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: json['user_id']! as String,
          displayName: json['display_name']! as String,
          avatarUrl: json['avatar_url'] as String?,
          currentPartnershipId: json['current_partnership_id'] as String?,
          updatedAt: updatedAt,
        ),
      ),
    );
    return _fromJson(json);
  }
}
