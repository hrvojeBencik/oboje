import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../features/profile/data/avatar_storage.dart';

/// In-memory [AvatarStorage] for [Environment.test]. `prod` uses
/// `SupabaseAvatarStorage` instead (see
/// `features/profile/data/supabase_avatar_storage.dart`).
@LazySingleton(as: AvatarStorage, env: [Environment.test])
class FakeAvatarStorage implements AvatarStorage {
  final Map<String, Uint8List> files = <String, Uint8List>{};

  /// One entry per [download] call, in call order.
  final List<String> downloads = <String>[];

  int _counter = 0;
  bool _failNext = false;

  /// The next [upload] or [delete] call throws. Consumed once.
  void failNext() => _failNext = true;

  void _maybeFail() {
    if (!_failNext) return;
    _failNext = false;
    throw StateError('storage failed (forced by failNext)');
  }

  @override
  Future<String> upload(String userId, Uint8List jpeg) async {
    _maybeFail();
    final String path = '$userId/avatar_${_counter++}.jpg';
    files[path] = jpeg;
    return path;
  }

  @override
  Future<Uint8List> download(String path) async {
    downloads.add(path);
    final Uint8List? bytes = files[path];
    if (bytes == null) {
      throw StateError('FakeAvatarStorage: no file at $path');
    }
    return bytes;
  }

  @override
  Future<void> delete(String path) async {
    _maybeFail();
    files.remove(path);
  }

  @override
  Future<void> deleteAll(String userId) async {
    files.removeWhere((String path, _) => path.startsWith('$userId/'));
  }
}
