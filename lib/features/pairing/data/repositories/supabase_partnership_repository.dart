import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/remote_json.dart';
import '../../domain/entities/partnership.dart';
import '../../domain/repositories/partnership_repository.dart';

/// The exact `raise` message strings used by `create_partnership`,
/// `join_partnership`, `refresh_invite_code` and `disconnect_partnership`
/// (`supabase/migrations/20260911000300_functions.sql`,
/// `20261129000400_solo_spaces.sql`).
const List<String> _knownFailureCodes = [
  'already_has_partnership',
  'code_generation_failed',
  'invalid_code',
  'expired',
  'own_code',
  'already_paired',
  'no_active_partnership',
  'no_pending_partnership',
  'currency_mismatch',
  'not_authenticated',
  'invalid_currency',
  'invalid_budget',
];

/// Picks the newest pending-or-active row of [rows], if any; archived rows
/// never count as "current".
///
/// The same partnership can be in [rows] twice: when the user moves from
/// `user2_id` to `user1_id` (their partner deleted their account), the
/// `user2_id` stream is never told its row left the filter and keeps the old
/// one. Only the latest version of each partnership counts.
@visibleForTesting
Map<String, dynamic>? pickCurrentPartnership(List<Map<String, dynamic>> rows) {
  DateTime at(Map<String, dynamic> r, String key) =>
      DateTime.parse(r[key]! as String);
  final Map<Object?, Map<String, dynamic>> latest =
      <Object?, Map<String, dynamic>>{};
  for (final Map<String, dynamic> r in rows) {
    final Map<String, dynamic>? known = latest[r['id']];
    if (known == null || at(r, 'updated_at').isAfter(at(known, 'updated_at'))) {
      latest[r['id']] = r;
    }
  }
  final List<Map<String, dynamic>> candidates =
      latest.values
          .where(
            (Map<String, dynamic> r) =>
                r['status'] == 'pending' || r['status'] == 'active',
          )
          .toList()
        ..sort(
          (Map<String, dynamic> a, Map<String, dynamic> b) =>
              at(b, 'created_at').compareTo(at(a, 'created_at')),
        );
  return candidates.isEmpty ? null : candidates.first;
}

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

  /// [watchCurrent]'s two underlying `partnerships` realtime streams
  /// (`user1_id = uid` and `user2_id = uid`) are wrapped in
  /// [_ResilientRealtimeSub] rather than listened to directly: a
  /// socket/DNS error used to reach `controller.addError`, which tore down
  /// `SessionCubit`'s subscription and left it (and the Splash screen)
  /// hanging forever with no retry. Now such an error is caught, logged,
  /// and the underlying stream is re-opened with backoff instead.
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
      final Map<String, dynamic>? row = pickCurrentPartnership(
        <Map<String, dynamic>>[...rows1, ...rows2],
      );
      controller.add(row == null ? null : _mirror(row));
    }

    final _ResilientRealtimeSub sub1 = _ResilientRealtimeSub(
      label: 'partnerships(user1_id=$uid)',
      open: () => _client
          .from('partnerships')
          .stream(primaryKey: <String>['id'])
          .eq('user1_id', uid),
      onRows: (rows) {
        rows1 = rows;
        seen1 = true;
        emitCombined();
      },
    )..start();
    final _ResilientRealtimeSub sub2 = _ResilientRealtimeSub(
      label: 'partnerships(user2_id=$uid)',
      open: () => _client
          .from('partnerships')
          .stream(primaryKey: <String>['id'])
          .eq('user2_id', uid),
      onRows: (rows) {
        rows2 = rows;
        seen2 = true;
        emitCombined();
      },
    )..start();

    controller.onCancel = () async {
      await sub1.cancel();
      await sub2.cancel();
    };
    return controller.stream;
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
  Future<Partnership> join(String code, {bool bringData = false}) async {
    try {
      final Map<String, dynamic> json = await _client.rpc<Map<String, dynamic>>(
        'join_partnership',
        params: <String, Object?>{
          'p_code': code.trim().toUpperCase(),
          if (bringData) 'p_bring_data': true,
        },
      );
      return _mirror(json);
    } on PostgrestException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<Partnership> refreshInviteCode() async {
    try {
      final Map<String, dynamic> json = await _client.rpc<Map<String, dynamic>>(
        'refresh_invite_code',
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

  @override
  Future<void> setCurrency(String currency) async {
    try {
      final Map<String, dynamic> json = await _client.rpc<Map<String, dynamic>>(
        'set_partnership_currency',
        params: <String, Object?>{'p_currency': currency},
      );
      // Mirror the server's row at once; the partner receives it through
      // the `partnerships` realtime stream / pull.
      _mirror(json);
    } on PostgrestException catch (e) {
      throw _mapError(e);
    } on PairingFailure {
      rethrow;
    } on Exception {
      // Socket / DNS / timeout: the server was not reached.
      throw const PairingFailure('offline');
    }
  }

  @override
  Future<void> setMonthlyBudget(int? cents) async {
    try {
      final Map<String, dynamic> json = await _client.rpc<Map<String, dynamic>>(
        'set_partnership_monthly_budget',
        params: <String, Object?>{'p_cents': cents},
      );
      // Mirror the server's row at once; the partner receives it through
      // the `partnerships` realtime stream / pull.
      // `force`: this is the server's answer, whatever the local clock said.
      await _db.partnershipDao.applyRemote(
        RemoteJson.toPartnershipRow(json),
        force: true,
      );
    } on PostgrestException catch (e) {
      throw _mapError(e);
    } on PairingFailure {
      rethrow;
    } on Exception {
      // Socket / DNS / timeout: the server was not reached.
      throw const PairingFailure('offline');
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
    plusUntil: row.plusUntil,
    monthlyBudgetCents: row.monthlyBudgetCents,
  );

  PairingFailure _mapError(PostgrestException e) {
    for (final String code in _knownFailureCodes) {
      if (e.message.contains(code)) return PairingFailure(code);
    }
    return const PairingFailure('unknown');
  }
}

/// Keeps a Supabase realtime `stream()` alive across socket/DNS errors:
/// on error, logs and re-opens [open] after an exponential backoff (1s,
/// 2s, 4s, ... capped at 30s; reset to 1s after the next successful data
/// event) instead of letting the error propagate to the caller.
class _ResilientRealtimeSub {
  _ResilientRealtimeSub({
    required this.label,
    required this.open,
    required this.onRows,
  });

  final String label;
  final Stream<List<Map<String, dynamic>>> Function() open;
  final void Function(List<Map<String, dynamic>> rows) onRows;

  static const Duration _initialBackoff = Duration(seconds: 1);
  static const Duration _maxBackoff = Duration(seconds: 30);

  StreamSubscription<List<Map<String, dynamic>>>? _sub;
  Timer? _retryTimer;
  Duration _backoff = _initialBackoff;
  bool _cancelled = false;

  void start() => _subscribe();

  void _subscribe() {
    if (_cancelled) return;
    _sub = open().listen(
      (rows) {
        _backoff = _initialBackoff;
        onRows(rows);
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint(
          '$label: realtime stream error, retrying in $_backoff: $error',
        );
        unawaited(_sub?.cancel());
        _scheduleRetry();
      },
    );
  }

  void _scheduleRetry() {
    if (_cancelled) return;
    _retryTimer?.cancel();
    final Duration delay = _backoff;
    _retryTimer = Timer(delay, () {
      if (!_cancelled) _subscribe();
    });
    _backoff = Duration(
      milliseconds: math.min(
        _backoff.inMilliseconds * 2,
        _maxBackoff.inMilliseconds,
      ),
    );
  }

  Future<void> cancel() async {
    _cancelled = true;
    _retryTimer?.cancel();
    await _sub?.cancel();
  }
}
