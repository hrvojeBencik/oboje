import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/remote_json.dart';
import '../../domain/entities/partnership.dart';
import '../../domain/repositories/partnership_repository.dart';

/// The exact `raise` message strings used by `create_partnership`,
/// `join_partnership` and `disconnect_partnership`
/// (`supabase/migrations/20260911000300_functions.sql`).
const List<String> _knownFailureCodes = [
  'already_has_partnership',
  'code_generation_failed',
  'invalid_code',
  'expired',
  'own_code',
  'already_paired',
  'no_active_partnership',
  'not_authenticated',
];

/// [PartnershipRepository] backed by Supabase: the pairing RPCs for
/// mutations, `partnerships` realtime streams for [watchCurrent]. Every
/// row read is also mirrored into Drift via
/// [PartnershipDao.applyRemote](../../../../core/db/daos/partnership_dao.dart)
/// so Home can read it offline and Task 6's `SessionCubit` can watch it
/// locally. `test` uses `FakePartnershipRepository` instead (see
/// `core/testing/fake_partnership_repository.dart`).
@LazySingleton(as: PartnershipRepository, env: [Environment.prod])
class SupabasePartnershipRepository implements PartnershipRepository {
  SupabasePartnershipRepository(this._client, this._db);

  final SupabaseClient _client;
  final AppDatabase _db;

  String _requireUid() {
    final String? uid = _client.auth.currentUser?.id;
    if (uid == null) throw const PairingFailure('not_authenticated');
    return uid;
  }

  @override
  Stream<Partnership?> watchCurrent() {
    final String uid = _requireUid();
    final StreamController<Partnership?> controller =
        StreamController<Partnership?>.broadcast();
    List<Map<String, dynamic>> rows1 = const <Map<String, dynamic>>[];
    List<Map<String, dynamic>> rows2 = const <Map<String, dynamic>>[];
    bool seen1 = false;
    bool seen2 = false;

    void emitCombined() {
      if (!seen1 || !seen2) return;
      final Map<String, dynamic>? row = _pickCurrent(<Map<String, dynamic>>[
        ...rows1,
        ...rows2,
      ]);
      controller.add(row == null ? null : _mirror(row));
    }

    final StreamSubscription<List<Map<String, dynamic>>> sub1 = _client
        .from('partnerships')
        .stream(primaryKey: <String>['id'])
        .eq('user1_id', uid)
        .listen((List<Map<String, dynamic>> rows) {
          rows1 = rows;
          seen1 = true;
          emitCombined();
        }, onError: controller.addError);
    final StreamSubscription<List<Map<String, dynamic>>> sub2 = _client
        .from('partnerships')
        .stream(primaryKey: <String>['id'])
        .eq('user2_id', uid)
        .listen((List<Map<String, dynamic>> rows) {
          rows2 = rows;
          seen2 = true;
          emitCombined();
        }, onError: controller.addError);

    controller.onCancel = () async {
      await sub1.cancel();
      await sub2.cancel();
    };
    return controller.stream;
  }

  /// Picks the newest pending-or-active row, if any; archived rows never
  /// count as "current".
  Map<String, dynamic>? _pickCurrent(List<Map<String, dynamic>> rows) {
    final List<Map<String, dynamic>> candidates =
        rows
            .where(
              (Map<String, dynamic> r) =>
                  r['status'] == 'pending' || r['status'] == 'active',
            )
            .toList()
          ..sort(
            (Map<String, dynamic> a, Map<String, dynamic> b) =>
                (b['created_at']! as String).compareTo(
                  a['created_at']! as String,
                ),
          );
    return candidates.isEmpty ? null : candidates.first;
  }

  @override
  Future<Partnership> create({required String currency}) async {
    try {
      final Map<String, dynamic> json = await _client.rpc<Map<String, dynamic>>(
        'create_partnership',
        params: <String, Object?>{'p_currency': currency},
      );
      return _mirror(json);
    } on PostgrestException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<Partnership> join(String code) async {
    try {
      final Map<String, dynamic> json = await _client.rpc<Map<String, dynamic>>(
        'join_partnership',
        params: <String, Object?>{'p_code': code.trim().toUpperCase()},
      );
      return _mirror(json);
    } on PostgrestException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _client.rpc<void>('disconnect_partnership');
    } on PostgrestException catch (e) {
      throw _mapError(e);
    }
  }

  Partnership _mirror(Map<String, dynamic> json) {
    final PartnershipRow row = RemoteJson.toPartnershipRow(json);
    unawaited(_db.partnershipDao.applyRemote(row));
    return _toEntity(row);
  }

  Partnership _toEntity(PartnershipRow row) => Partnership(
    id: row.id,
    user1Id: row.user1Id,
    user2Id: row.user2Id,
    inviteCode: row.inviteCode,
    inviteExpiresAt: row.inviteExpiresAt,
    status: row.status,
    currency: row.currency,
    connectedAt: row.connectedAt,
    archivedAt: row.archivedAt,
  );

  PairingFailure _mapError(PostgrestException e) {
    for (final String code in _knownFailureCodes) {
      if (e.message.contains(code)) return PairingFailure(code);
    }
    return const PairingFailure('unknown');
  }
}
