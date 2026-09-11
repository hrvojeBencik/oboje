import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

/// [ProfileRepository] backed by Supabase: `profiles` realtime streams for
/// reads, a direct `update` for [updateDisplayName], and
/// [PartnershipDao.applyRemoteProfile] for mirroring rows (own profile and
/// partner's) into Drift so Home can read names offline. `test` uses
/// `FakeProfileRepository` instead (see
/// `core/testing/fake_profile_repository.dart`).
///
/// [updateDisplayName] is a direct, awaited write rather than going
/// through [AppDatabase]'s local-first outbox: that outbox is only
/// drained by `SyncEngine`, which doesn't start until the caller has an
/// active partnership — but a display name is set *before* pairing, on
/// first sign-in. Routing it through the outbox would leave the write
/// stranded locally with nothing to push it to Supabase, so `getMine`/
/// `watchMine` (and therefore `SessionCubit`) would never see it. See
/// `ProfileSetupCubit` and `SessionCubit.refreshProfile`.
@LazySingleton(as: ProfileRepository, env: [Environment.prod])
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client, this._db);

  final SupabaseClient _client;
  final AppDatabase _db;

  /// Broadcasts the row [updateDisplayName] just wrote to Supabase, so a
  /// [watchMine] subscriber advances immediately instead of depending on
  /// `profiles` being in the `supabase_realtime` publication (it is, as of
  /// `20260911000400_profiles_realtime.sql`, but this keeps the UI correct
  /// even if realtime is slow, disabled, or misconfigured again).
  final StreamController<Profile?> _updates =
      StreamController<Profile?>.broadcast();

  String get _uid => _client.auth.currentUser!.id;

  @override
  Stream<Profile?> watchMine() {
    final Stream<Profile?> remote = _client
        .from('profiles')
        .stream(primaryKey: <String>['user_id'])
        .eq('user_id', _uid)
        .map(
          (List<Map<String, dynamic>> rows) =>
              rows.isEmpty ? null : _mirror(rows.first),
        );
    return _merge(remote, _updates.stream);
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
    // `profiles_update`'s RLS policy only allows `update` (there is no
    // `insert` policy: rows are created by the `handle_new_user` trigger),
    // so this must be an `update`, never an `upsert`. `.select()` makes
    // Postgrest return the updated row so it can be mirrored and
    // broadcast without a second round trip.
    final List<Map<String, dynamic>> rows = await _client
        .from('profiles')
        .update(<String, dynamic>{'display_name': name})
        .eq('user_id', _uid)
        .select();
    if (rows.isEmpty) return;
    _updates.add(_mirror(rows.first));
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

  /// Combines [a] and [b] into one broadcast stream that forwards every
  /// event from either, without replaying anything emitted before a
  /// listener subscribes (same contract as a plain [StreamController]).
  static Stream<Profile?> _merge(Stream<Profile?> a, Stream<Profile?> b) {
    StreamSubscription<Profile?>? subA;
    StreamSubscription<Profile?>? subB;
    late final StreamController<Profile?> controller;
    controller = StreamController<Profile?>.broadcast(
      onListen: () {
        subA = a.listen(controller.add, onError: controller.addError);
        subB = b.listen(controller.add, onError: controller.addError);
      },
      onCancel: () async {
        await subA?.cancel();
        await subB?.cancel();
      },
    );
    return controller.stream;
  }
}
