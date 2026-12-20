import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/settings/presentation/bloc/sign_out_cubit.dart';
import 'package:oboje_app/features/settings/presentation/bloc/sign_out_state.dart';

class _MockSyncEngine extends Mock implements SyncEngine {}

class _MockSignOut extends Mock implements SignOutUseCase {}

class _MockSession extends Mock implements SessionCubit {}

void main() {
  late AppDatabase db;
  late _MockSyncEngine syncEngine;
  late _MockSignOut signOut;
  late _MockSession session;
  // What a drain leaves in the outbox: nothing by default.
  late Future<void> Function() onDrain;

  SignOutCubit build() => SignOutCubit(syncEngine, db, signOut, session);

  Future<void> queue(int n) async {
    for (var i = 0; i < n; i++) {
      await db.outboxDao.enqueue(
        tableName: 'lists',
        rowId: 'l$i',
        op: OutboxOp.upsert,
        payload: {'id': 'l$i'},
      );
    }
  }

  setUp(() {
    db = AppDatabase.forTesting();
    syncEngine = _MockSyncEngine();
    signOut = _MockSignOut();
    session = _MockSession();
    onDrain = () async {};
    when(() => syncEngine.drain()).thenAnswer((_) => onDrain());
    when(() => signOut.call()).thenAnswer((_) async {});
    when(() => session.markUserInitiatedSignOut()).thenReturn(null);
    when(() => session.cancelUserInitiatedSignOut()).thenReturn(null);
  });

  tearDown(() async {
    await db.close();
  });

  test('empty outbox signs out straight away, no confirmation', () async {
    final cubit = build();

    await cubit.requestSignOut();

    verify(() => syncEngine.drain()).called(1);
    verify(() => session.markUserInitiatedSignOut()).called(1);
    verify(() => signOut.call()).called(1);
    expect(cubit.state, isA<SignOutIdle>());
  });

  test('a drain that empties the outbox means no confirmation', () async {
    await queue(2);
    onDrain = () async {
      for (final row in await db.outboxDao.pending()) {
        await db.outboxDao.markDone(row.seq);
      }
    };
    final cubit = build();

    await cubit.requestSignOut();

    verify(() => signOut.call()).called(1);
    expect(cubit.state, isA<SignOutIdle>());
  });

  test('entries still pending after the drain ask for confirmation, '
      'with the count, and do not sign out', () async {
    await queue(3);
    final cubit = build();

    await cubit.requestSignOut();

    expect(cubit.state, const SignOutState.needsConfirmation(3));
    verify(() => syncEngine.drain()).called(1);
    verifyNever(() => signOut.call());
    verifyNever(() => session.markUserInitiatedSignOut());
  });

  test('cancel keeps the user signed in', () async {
    await queue(1);
    final cubit = build();
    await cubit.requestSignOut();

    cubit.cancel();

    expect(cubit.state, isA<SignOutIdle>());
    verifyNever(() => signOut.call());
  });

  test('confirm signs out, marked as user-initiated', () async {
    await queue(1);
    final cubit = build();
    await cubit.requestSignOut();

    await cubit.confirm();

    verifyInOrder([
      () => session.markUserInitiatedSignOut(),
      () => signOut.call(),
    ]);
  });

  test('a failing sign-out reports failure and clears the intent', () async {
    when(() => signOut.call()).thenThrow(Exception('network'));
    final cubit = build();

    await cubit.requestSignOut();

    expect(cubit.state, isA<SignOutFailed>());
    verify(() => session.cancelUserInitiatedSignOut()).called(1);
  });

  // testWidgets runs in a fake-time zone: tester.pump(duration) advances
  // the clock without really waiting.
  testWidgets('a drain that never completes is abandoned after 8 seconds and '
      'the pending count decides', (tester) async {
    await tester.runAsync(() => queue(2));
    onDrain = () => Completer<void>().future; // never completes
    final cubit = build();

    final request = cubit.requestSignOut();
    await tester.pump(const Duration(seconds: 7));
    expect(cubit.state, isA<SignOutWorking>());

    await tester.pump(const Duration(seconds: 2));
    // The count query runs on the real event loop once the timeout fired.
    await tester.runAsync(() => request);

    expect(cubit.state, const SignOutState.needsConfirmation(2));
    verifyNever(() => signOut.call());
  });

  test('the screen closing while signing out is not an error, and the '
      'intent to sign out stays', () async {
    final gate = Completer<void>();
    when(() => signOut.call()).thenAnswer((_) => gate.future);
    final cubit = build();

    final signingOut = cubit.requestSignOut();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // The session ends and the Settings screen, with its cubit, goes away.
    await cubit.close();
    gate.complete();

    await expectLater(signingOut, completes);
    verifyNever(() => session.cancelUserInitiatedSignOut());
  });
}
