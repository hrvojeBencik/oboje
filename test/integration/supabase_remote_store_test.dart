@Tags(['integration'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:twogether_app/core/config/app_config.dart';
import 'package:twogether_app/core/sync/remote_store.dart';
import 'package:twogether_app/core/sync/supabase_remote_store.dart';

/// Runs `SupabaseRemoteStore.pullSince` against the real Supabase project,
/// as a signed-in user, to catch anything a unit test can't: wrong table
/// name, wrong filter column, RLS denying a read it shouldn't, wire-format
/// mismatches. Excluded from `flutter test` by default (see
/// `dart_test.yaml`'s `integration` tag and `.github/workflows/ci.yml`'s
/// `--exclude-tags integration`) and skipped unless run with
/// `--dart-define=SUPABASE_TEST_EMAIL=... --dart-define=SUPABASE_TEST_PASSWORD=...`
/// on top of the usual `--dart-define-from-file=env/dev.json`, for a test
/// account that already belongs to an active partnership:
///
/// ```bash
/// flutter test test/integration/supabase_remote_store_test.dart \
///   --dart-define-from-file=env/dev.json \
///   --dart-define=SUPABASE_TEST_EMAIL=... \
///   --dart-define=SUPABASE_TEST_PASSWORD=...
/// ```
const _testEmail = String.fromEnvironment('SUPABASE_TEST_EMAIL');
const _testPassword = String.fromEnvironment('SUPABASE_TEST_PASSWORD');

void main() {
  test(
    'pullSince returns lists for the signed-in user\'s partnership',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseAnonKey,
      );
      final client = Supabase.instance.client;
      addTearDown(() async {
        await client.auth.signOut();
        await Supabase.instance.dispose();
      });

      await client.auth.signInWithPassword(
        email: _testEmail,
        password: _testPassword,
      );
      final uid = client.auth.currentUser!.id;
      final profile = await client
          .from('profiles')
          .select('current_partnership_id')
          .eq('user_id', uid)
          .single();
      final partnershipId = profile['current_partnership_id'] as String?;
      expect(
        partnershipId,
        isNotNull,
        reason: 'test account must have an active partnership',
      );

      final store = SupabaseRemoteStore(client);
      final changes = await store.pullSince('lists', partnershipId!, null);

      expect(changes, isA<List<RemoteChange>>());
    },
    skip: _testEmail.isEmpty
        ? 'set SUPABASE_TEST_EMAIL/SUPABASE_TEST_PASSWORD to run against the real Supabase project'
        : false,
  );
}
