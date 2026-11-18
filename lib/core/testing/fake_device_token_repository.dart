import 'package:injectable/injectable.dart';

import '../../features/push/domain/device_token_repository.dart';

/// In-memory [DeviceTokenRepository] for [Environment.test]; `prod` uses
/// `SupabaseDeviceTokenRepository`.
@LazySingleton(as: DeviceTokenRepository, env: [Environment.test])
class FakeDeviceTokenRepository implements DeviceTokenRepository {
  /// The registered tokens, by token.
  final Map<String, DeviceRegistration> tokens = <String, DeviceRegistration>{};

  /// Every call, in order, as `upsert:<token>` / `delete:<token>`.
  final List<String> calls = <String>[];

  /// When set, the next calls throw it (simulates being offline).
  Object? failWith;

  @override
  Future<void> upsert(DeviceRegistration registration) async {
    calls.add('upsert:${registration.token}');
    if (failWith != null) throw failWith!;
    tokens[registration.token] = registration;
  }

  @override
  Future<void> delete(String token) async {
    calls.add('delete:$token');
    if (failWith != null) throw failWith!;
    tokens.remove(token);
  }
}
