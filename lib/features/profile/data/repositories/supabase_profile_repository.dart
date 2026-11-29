import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../avatar_uploader.dart';

/// [ProfileRepository] backed by Supabase: `profiles` realtime streams for
/// reads, a direct `update` for [updateDisplayName] and the photo
/// ([setAvatar], [removeAvatar]), and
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
  SupabaseProfileRepository(this._client, this._db, this._avatars);

  final SupabaseClient _client;
  final AppDatabase _db;
  final AvatarUploader _avatars;

  /// Broadcasts the row [updateDisplayName] just wrote to Supabase, so a
  /// [watchMine] subscriber advances immediately instead of depending on
  /// `profiles` being in the `supabase_realtime` publication (it is, as of
  /// `20260911000400_profiles_realtime.sql`, but this keeps the UI correct
  /// even if realtime is slow, disabled, or misconfigured again).
  final StreamController<Profile?> _updates =
      StreamController<Profile?>.broadcast();

  String get _uid => _client.auth.currentUser!.id;

  /// The `profiles` realtime stream is wrapped in [_ResilientRealtimeSub]
  /// rather than listened to directly: a socket/DNS error used to
  /// terminate this stream (and, through it, `SessionCubit`'s
  /// subscription), leaving the Splash screen hanging forever with no
  /// retry. Now such an error is caught, logged, and the underlying
  /// stream is re-opened with backoff instead.
  @override
  Stream<Profile?> watchMine() {
    final String uid = _uid;
    final StreamController<Profile?> remoteController =
        StreamController<Profile?>.broadcast();
    final _ResilientRealtimeSub sub = _ResilientRealtimeSub(
      label: 'profiles(user_id=$uid)',
      open: () => _client
          .from('profiles')
          .stream(primaryKey: <String>['user_id'])
          .eq('user_id', uid),
      onRows: (rows) {
        remoteController.add(rows.isEmpty ? null : _mirror(rows.first));
      },
    )..start();
    remoteController.onCancel = sub.cancel;
    return _merge(remoteController.stream, _updates.stream);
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
  Future<void> updateDisplayName(String name) =>
      _update(<String, dynamic>{'display_name': name});

  @override
  Future<void> setAvatar(Uint8List jpeg) async {
    await _avatars.replace(
      userId: _uid,
      jpeg: jpeg,
      oldPath: await _avatarPath(),
      commit: (String path) => _update(<String, dynamic>{'avatar_url': path}),
    );
  }

  @override
  Future<void> removeAvatar() async {
    await _avatars.remove(
      oldPath: await _avatarPath(),
      commit: () => _update(<String, dynamic>{'avatar_url': null}),
    );
  }

  Future<String?> _avatarPath() async {
    final Map<String, dynamic>? row = await _client
        .from('profiles')
        .select('avatar_url')
        .eq('user_id', _uid)
        .maybeSingle();
    return row?['avatar_url'] as String?;
  }

  Future<void> _update(Map<String, dynamic> values) async {
    // `profiles_update`'s RLS policy only allows `update` (there is no
    // `insert` policy: rows are created by the `handle_new_user` trigger),
    // so this must be an `update`, never an `upsert`. `.select()` makes
    // Postgrest return the updated row so it can be mirrored and
    // broadcast without a second round trip.
    final List<Map<String, dynamic>> rows = await _client
        .from('profiles')
        .update(values)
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

  @override
  Stream<Profile?> watchUser(String userId) {
    final StreamController<Profile?> controller =
        StreamController<Profile?>.broadcast();
    final _ResilientRealtimeSub sub = _ResilientRealtimeSub(
      label: 'profiles(user_id=$userId)',
      open: () => _client
          .from('profiles')
          .stream(primaryKey: <String>['user_id'])
          .eq('user_id', userId),
      onRows: (rows) {
        controller.add(rows.isEmpty ? null : _mirror(rows.first));
      },
    )..start();
    controller.onCancel = sub.cancel;
    return controller.stream;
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
