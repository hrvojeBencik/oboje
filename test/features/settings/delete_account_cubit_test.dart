import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/auth/domain/usecases/delete_account_use_case.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/settings/presentation/bloc/delete_account_cubit.dart';
import 'package:oboje_app/features/settings/presentation/bloc/delete_account_state.dart';

class _MockSyncEngine extends Mock implements SyncEngine {}

class _MockDelete extends Mock implements DeleteAccountUseCase {}

class _MockSession extends Mock implements SessionCubit {}

void main() {
  late _MockSyncEngine syncEngine;
  late _MockDelete deleteAccount;
  late _MockSession session;

  DeleteAccountCubit build() =>
      DeleteAccountCubit(syncEngine, deleteAccount, session);

  setUp(() {
    syncEngine = _MockSyncEngine();
    deleteAccount = _MockDelete();
    session = _MockSession();
    when(() => syncEngine.drain()).thenAnswer((_) async {});
    when(() => deleteAccount.call()).thenAnswer((_) async {});
    when(() => session.isOffline).thenReturn(false);
    when(() => session.markUserInitiatedSignOut()).thenReturn(null);
    when(() => session.cancelUserInitiatedSignOut()).thenReturn(null);
  });

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'success: marks the sign-out user-initiated, deletes, emits deleted',
    build: build,
    act: (cubit) => cubit.delete(),
    expect: () => [
      const DeleteAccountState.working(),
      const DeleteAccountState.deleted(),
    ],
    verify: (_) {
      verifyInOrder([
        () => session.markUserInitiatedSignOut(),
        () => deleteAccount.call(),
      ]);
      verifyNever(() => session.cancelUserInitiatedSignOut());
    },
  );

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'a failing pre-delete sync does not stop the deletion',
    setUp: () => when(() => syncEngine.drain()).thenThrow(Exception('x')),
    build: build,
    act: (cubit) => cubit.delete(),
    expect: () => [
      const DeleteAccountState.working(),
      const DeleteAccountState.deleted(),
    ],
  );

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'failure: reports failed, keeps the session and local data',
    setUp: () =>
        when(() => deleteAccount.call())
            .thenThrow(const AccountDeletionFailure()),
    build: build,
    act: (cubit) => cubit.delete(),
    expect: () => [
      const DeleteAccountState.working(),
      const DeleteAccountState.failed(),
    ],
    verify: (_) => verify(() => session.cancelUserInitiatedSignOut()).called(1),
  );

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'unexpected error is a failure too',
    setUp: () => when(() => deleteAccount.call()).thenThrow(StateError('boom')),
    build: build,
    act: (cubit) => cubit.delete(),
    expect: () => [
      const DeleteAccountState.working(),
      const DeleteAccountState.failed(),
    ],
    verify: (_) => verify(() => session.cancelUserInitiatedSignOut()).called(1),
  );

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'offline (known up front): no request is made and nothing is marked',
    setUp: () => when(() => session.isOffline).thenReturn(true),
    build: build,
    act: (cubit) => cubit.delete(),
    expect: () => [const DeleteAccountState.offline()],
    verify: (_) {
      verifyNever(() => deleteAccount.call());
      verifyNever(() => session.markUserInitiatedSignOut());
    },
  );

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'offline (request could not reach the server): emits offline, no wipe',
    setUp: () =>
        when(() => deleteAccount.call())
            .thenThrow(const AccountDeletionFailure(offline: true)),
    build: build,
    act: (cubit) => cubit.delete(),
    expect: () => [
      const DeleteAccountState.working(),
      const DeleteAccountState.offline(),
    ],
    verify: (_) => verify(() => session.cancelUserInitiatedSignOut()).called(1),
  );

  blocTest<DeleteAccountCubit, DeleteAccountState>(
    'cancel: without delete() nothing is called',
    build: build,
    act: (cubit) => cubit.reset(),
    expect: () => [const DeleteAccountState.idle()],
    verify: (_) {
      verifyNever(() => deleteAccount.call());
      verifyNever(() => session.markUserInitiatedSignOut());
    },
  );

  test('a second delete while one is running is ignored', () async {
    final Completer<void> gate = Completer<void>();
    when(() => deleteAccount.call()).thenAnswer((_) => gate.future);
    final DeleteAccountCubit cubit = build();

    final Future<void> first = cubit.delete();
    await Future<void>.delayed(Duration.zero);
    await cubit.delete();
    gate.complete();
    await first;

    verify(() => deleteAccount.call()).called(1);
    await cubit.close();
  });

  test('the screen closing while the deletion runs is not an error, and '
      'the intent to sign out stays', () async {
    final Completer<void> gate = Completer<void>();
    when(() => deleteAccount.call()).thenAnswer((_) => gate.future);
    final DeleteAccountCubit cubit = build();

    final Future<void> deleting = cubit.delete();
    await Future<void>.delayed(Duration.zero);
    // The session ends and the Settings screen, with its cubit, goes away.
    await cubit.close();
    gate.complete();

    await expectLater(deleting, completes);
    verifyNever(() => session.cancelUserInitiatedSignOut());
  });
}
