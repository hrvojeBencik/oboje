import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/features/pairing/data/repositories/supabase_partnership_repository.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';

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

/// `_mirror` writes the row to Drift without awaiting it.
Future<void> _mirrored() =>
    Future<void>.delayed(const Duration(milliseconds: 50));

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

  group('setMonthlyBudget', () {
    Map<String, dynamic> budgetRow({
      int? cents,
      String updatedAt = '2026-12-10T00:00:00Z',
    }) => <String, dynamic>{
      'id': 'p1',
      'user1_id': 'u1',
      'user2_id': 'u2',
      'invite_code': 'ABC123',
      'invite_expires_at': '2026-09-12T00:00:00Z',
      'status': 'active',
      'currency': 'EUR',
      'connected_at': '2026-09-11T00:00:00Z',
      'archived_at': null,
      'monthly_budget_cents': cents,
      'created_at': '2026-09-11T00:00:00Z',
      'updated_at': updatedAt,
    };

    test('sets the limit via RPC and mirrors the row into Drift', () async {
      rpcReturns(() async => budgetRow(cents: 150000));

      await repository.setMonthlyBudget(150000);

      verify(
        () => client.rpc<Map<String, dynamic>>(
          'set_partnership_monthly_budget',
          params: <String, Object?>{'p_cents': 150000},
        ),
      ).called(1);
      final PartnershipRow? row = await (db.select(
        db.partnerships,
      )..where((t) => t.id.equals('p1'))).getSingleOrNull();
      expect(row?.monthlyBudgetCents, 150000);
    });

    test('clears the limit when passed null', () async {
      rpcReturns(() async => budgetRow(cents: 150000));
      await repository.setMonthlyBudget(150000);

      rpcReturns(
        () async => budgetRow(cents: null, updatedAt: '2026-12-10T00:05:00Z'),
      );
      await repository.setMonthlyBudget(null);

      verify(
        () => client.rpc<Map<String, dynamic>>(
          'set_partnership_monthly_budget',
          params: <String, Object?>{'p_cents': null},
        ),
      ).called(1);
      final PartnershipRow? row = await (db.select(
        db.partnerships,
      )..where((t) => t.id.equals('p1'))).getSingleOrNull();
      expect(row?.monthlyBudgetCents, isNull);
    });

    for (final String code in <String>[
      'invalid_budget',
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
          repository.setMonthlyBudget(150000),
          throwsA(isA<PairingFailure>().having((e) => e.code, 'code', code)),
        );
      });
    }

    test('an unreachable server maps to "offline"', () async {
      rpcReturns(() => Future<Map<String, dynamic>>.error(Exception('socket')));
      await expectLater(
        repository.setMonthlyBudget(150000),
        throwsA(isA<PairingFailure>().having((e) => e.code, 'code', 'offline')),
      );
    });
  });

  group('joining and refreshing a code', () {
    Map<String, dynamic> row({String status = 'active'}) => <String, dynamic>{
      'id': 'p2',
      'user1_id': 'host',
      'user2_id': 'u1',
      'invite_code': 'ABC123',
      'invite_expires_at': '2026-09-12T00:00:00Z',
      'status': status,
      'currency': 'EUR',
      'connected_at': '2026-09-11T00:00:00Z',
      'archived_at': null,
      'created_at': '2026-09-11T00:00:00Z',
      'updated_at': '2026-09-23T00:00:00Z',
    };

    test('join sends the trimmed upper-case code and no bring flag', () async {
      rpcReturns(() async => row());

      final Partnership joined = await repository.join(' abc123 ');

      verify(
        () => client.rpc<Map<String, dynamic>>(
          'join_partnership',
          params: <String, Object?>{'p_code': 'ABC123'},
        ),
      ).called(1);
      expect(joined.id, 'p2');
      await _mirrored();
    });

    test('join with bringData tells the server', () async {
      rpcReturns(() async => row());

      await repository.join('ABC123', bringData: true);

      verify(
        () => client.rpc<Map<String, dynamic>>(
          'join_partnership',
          params: <String, Object?>{'p_code': 'ABC123', 'p_bring_data': true},
        ),
      ).called(1);
      await _mirrored();
    });

    for (final String code in <String>[
      'currency_mismatch',
      'invalid_code',
      'expired',
      'own_code',
      'already_paired',
    ]) {
      test('join maps the "$code" error', () async {
        rpcReturns(
          () => Future<Map<String, dynamic>>.error(
            PostgrestException(message: code),
          ),
        );
        await expectLater(
          repository.join('ABC123', bringData: true),
          throwsA(isA<PairingFailure>().having((e) => e.code, 'code', code)),
        );
      });
    }

    test('refreshInviteCode calls the RPC and returns the new row', () async {
      rpcReturns(() async => row(status: 'pending'));

      final Partnership refreshed = await repository.refreshInviteCode();

      verify(() => client.rpc<Map<String, dynamic>>('refresh_invite_code'))
          .called(1);
      expect(refreshed.inviteCode, 'ABC123');
      await _mirrored();
    });

    test('refreshInviteCode maps "no_pending_partnership"', () async {
      rpcReturns(
        () => Future<Map<String, dynamic>>.error(
          const PostgrestException(message: 'no_pending_partnership'),
        ),
      );
      await expectLater(
        repository.refreshInviteCode(),
        throwsA(
          isA<PairingFailure>().having(
            (e) => e.code,
            'code',
            'no_pending_partnership',
          ),
        ),
      );
    });
  });

  group('pickCurrentPartnership', () {
    Map<String, dynamic> row(
      String id,
      String status, {
      required String created,
      required String updated,
    }) => <String, dynamic>{
      'id': id,
      'status': status,
      'created_at': created,
      'updated_at': updated,
    };

    test('an outdated copy of an archived space does not win', () {
      final Map<String, dynamic>? current = pickCurrentPartnership([
        row(
          'old',
          'archived',
          created: '2026-11-01T10:00:00+00:00',
          updated: '2026-12-10T10:00:00+00:00',
        ),
        row(
          'new',
          'active',
          created: '2026-10-01T10:00:00+00:00',
          updated: '2026-12-10T10:00:00+00:00',
        ),
        // Still in the `user2_id` stream from before the partner left.
        row(
          'old',
          'active',
          created: '2026-11-01T10:00:00+00:00',
          updated: '2026-11-02T10:00:00+00:00',
        ),
      ]);
      expect(current?['id'], 'new');
    });

    test('the latest version of a kept space is used', () {
      final Map<String, dynamic>? current = pickCurrentPartnership([
        row(
          'p',
          'active',
          created: '2026-11-01T10:00:00+00:00',
          updated: '2026-11-02T10:00:00+00:00',
        ),
        row(
          'p',
          'pending',
          created: '2026-11-01T10:00:00+00:00',
          updated: '2026-12-01T10:00:00.5+00:00',
        ),
      ]);
      expect(current?['status'], 'pending');
    });

    test('nothing current when every space is archived', () {
      expect(
        pickCurrentPartnership([
          row(
            'p',
            'archived',
            created: '2026-11-01T10:00:00+00:00',
            updated: '2026-12-01T10:00:00+00:00',
          ),
        ]),
        isNull,
      );
    });
  });
}
