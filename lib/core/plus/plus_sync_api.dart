import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Asks the server to bring the partnership's Plus up to date from the
/// store: the `plus-sync` Edge Function checks both partners' RevenueCat
/// entitlements and moves `plus_until` forward when either is later.
/// Covers what the store webhook never reports: pairing again after
/// buying, the partner opening the app, a restore.
abstract class PlusSyncApi {
  /// Never throws; a failure only means the next launch tries again.
  Future<void> sync();
}

@LazySingleton(as: PlusSyncApi, env: [Environment.prod])
class SupabasePlusSyncApi implements PlusSyncApi {
  SupabasePlusSyncApi(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sync() async {
    try {
      await _client.functions
          .invoke('plus-sync')
          .timeout(const Duration(seconds: 20));
    } on Object catch (error) {
      debugPrint('plus-sync failed: ${error.runtimeType}');
    }
  }
}

/// [PlusSyncApi] for tests and the test environment: does nothing.
@LazySingleton(as: PlusSyncApi, env: [Environment.test])
class NoopPlusSyncApi implements PlusSyncApi {
  @override
  Future<void> sync() async {}
}
