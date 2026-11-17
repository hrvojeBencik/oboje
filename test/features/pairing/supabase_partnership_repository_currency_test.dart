import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/features/pairing/data/repositories/supabase_partnership_repository.dart';
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart';

class _MockClient extends Mock implements SupabaseClient {}

/// An awaitable stand-in for the builder `SupabaseClient.rpc` returns.
class _Rpc extends Fake
    implements PostgrestFilterBuilder<Map<String, dynamic>> {
  _Rpc(this._result);

  final Future<Map<String, dynamic>> Function() _result;

  @override
  Future<U> then<U>(
    FutureOr<U> Function(Map<String, dynamic>) onValue, {
    Function? onError,
  }) => _result().then<U>(onValue, onError: onError);
}

void main() {
  late _MockClient client;
  late AppDatabase db;
  late SupabasePartnershipRepository repository;

  setUp(() {
    client = _MockClient();
    db = AppDatabase(NativeDatabase.memory());
    repository = SupabasePartnershipRepository(client, db);
  });

  tearDown(() => db.close());

  void rpcReturns(Future<Map<String, dynamic>> Function() result) {
    when(
      () =>
          client.rpc<Map<String, dynamic>>(any(), params: any(named: 'params')),
    ).thenAnswer((_) => _Rpc(result));
  }

  test(
    'calls set_partnership_currency with the code and mirrors the row',
    () async {
      rpcReturns(
        () async => <String, dynamic>{
          'id': 'p1',
          'user1_id': 'u1',
          'user2_id': 'u2',
          'invite_code': 'ABC123',
          'invite_expires_at': '2026-09-12T00:00:00Z',
          'status': 'active',
          'currency': 'USD',
          'connected_at': '2026-09-11T00:00:00Z',
          'archived_at': null,
          'created_at': '2026-09-11T00:00:00Z',
          'updated_at': '2026-09-23T00:00:00Z',
        },
      );

      await repository.setCurrency('USD');

      verify(
        () => client.rpc<Map<String, dynamic>>(
          'set_partnership_currency',
          params: <String, Object?>{'p_currency': 'USD'},
        ),
      ).called(1);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final PartnershipRow? row = await (db.select(
        db.partnerships,
      )..where((t) => t.id.equals('p1'))).getSingleOrNull();
      expect(row?.currency, 'USD');
    },
  );

  for (final String code in <String>[
    'invalid_currency',
    'no_active_partnership',
    'not_authenticated',
  ]) {
    test('maps the "$code" error', () async {
      rpcReturns(
        () => Future<Map<String, dynamic>>.error(
          PostgrestException(message: code),
        ),
      );
      await expectLater(
        repository.setCurrency('USD'),
        throwsA(isA<PairingFailure>().having((e) => e.code, 'code', code)),
      );
    });
  }

  test('an unreachable server maps to "offline"', () async {
    rpcReturns(() => Future<Map<String, dynamic>>.error(Exception('socket')));
    await expectLater(
      repository.setCurrency('USD'),
      throwsA(isA<PairingFailure>().having((e) => e.code, 'code', 'offline')),
    );
  });
}
