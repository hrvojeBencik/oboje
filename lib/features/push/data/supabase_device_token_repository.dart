import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/device_token_repository.dart';

/// [DeviceTokenRepository] on Supabase. Registration goes through the
/// `register_device_token` function (not a plain upsert) so a token left
/// behind by the previous account on this phone is taken over instead of
/// being refused by row-level security.
@LazySingleton(as: DeviceTokenRepository, env: [Environment.prod])
class SupabaseDeviceTokenRepository implements DeviceTokenRepository {
  SupabaseDeviceTokenRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> upsert(DeviceRegistration registration) async {
    await _client.rpc<void>(
      'register_device_token',
      params: <String, dynamic>{
        'p_token': registration.token,
        'p_platform': registration.platform,
        'p_locale': registration.locale,
        'p_app_version': registration.appVersion,
      },
    );
  }

  @override
  Future<void> delete(String token) async {
    await _client.from('device_tokens').delete().eq('token', token);
  }
}
