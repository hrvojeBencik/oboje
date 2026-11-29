import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/pairing/data/solo_space_service.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/pairing/domain/usecases/join_partnership_use_case.dart';
import 'package:oboje_app/features/pairing/presentation/bloc/pairing_cubit.dart';
import 'package:oboje_app/features/pairing/presentation/bloc/pairing_state.dart';

class _MockJoinPartnership extends Mock implements JoinPartnershipUseCase {}

class _MockPartnershipRepository extends Mock
    implements PartnershipRepository {}

class _MockSoloSpaceService extends Mock implements SoloSpaceService {}

Future<void> _flush() async {
  for (int i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _MockJoinPartnership join;
  late _MockPartnershipRepository repository;
  late _MockSoloSpaceService solo;
  late StreamController<Partnership?> space;
  late List<AnalyticsRecord> records;
  final DateTime now = DateTime.utc(2026, 11, 29, 12);

  Partnership solospace({DateTime? expires}) => Partnership(
    id: 'p1',
    user1Id: 'u1',
    inviteCode: 'K7M2QX',
    inviteExpiresAt: expires ?? now.add(const Duration(hours: 5)),
    status: PartnershipStatus.pending,
    currency: 'EUR',
  );

  Future<PairingCubit> buildCubit({Partnership? initial}) async {
    final PairingCubit cubit = PairingCubit(
      repository,
      join,
      solo,
      FixedClock(now),
    );
    space.add(initial ?? solospace());
    await _flush();
    return cubit;
  }

  setUp(() {
    join = _MockJoinPartnership();
    repository = _MockPartnershipRepository();
    solo = _MockSoloSpaceService();
    space = StreamController<Partnership?>.broadcast();
    records = <AnalyticsRecord>[];
    Analytics.debugRecorder = records.add;
    when(() => repository.watchCurrent()).thenAnswer((_) => space.stream);
    when(() => solo.hasData()).thenAnswer((_) async => false);
    when(() => solo.flush()).thenAnswer((_) async {});
    when(() => join(any(), bringData: any(named: 'bringData')))
        .thenAnswer((_) async => solospace());
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await space.close();
  });

  group('invite', () {
    test('starts loading, then shows the solo space', () async {
      final PairingCubit cubit = PairingCubit(
        repository,
        join,
        solo,
        FixedClock(now),
      );
      expect(cubit.state, const PairingState.loading());
      space.add(solospace());
      await _flush();

      expect(cubit.state, PairingState.invite(solospace()));
      await cubit.close();
    });

    test('a space with a partner already is not an invite', () async {
      final PairingCubit cubit = PairingCubit(
        repository,
        join,
        solo,
        FixedClock(now),
      );
      space.add(
        solospace().copyWith(status: PartnershipStatus.active, user2Id: 'u2'),
      );
      await _flush();

      expect(cubit.state, const PairingState.loading());
      await cubit.close();
    });

    test('an expired code is replaced as soon as it is seen', () async {
      final Partnership fresh = solospace().copyWith(inviteCode: 'NEW123');
      when(() => repository.refreshInviteCode()).thenAnswer((_) async => fresh);

      final PairingCubit cubit = await buildCubit(
        initial: solospace(expires: now.subtract(const Duration(minutes: 1))),
      );

      verify(() => repository.refreshInviteCode()).called(1);
      expect(cubit.state, PairingState.invite(fresh));
      await cubit.close();
    });

    test('a code that cannot be replaced stays on screen', () async {
      final Partnership expired = solospace(
        expires: now.subtract(const Duration(minutes: 1)),
      );
      when(() => repository.refreshInviteCode())
          .thenThrow(const PairingFailure('offline'));

      final PairingCubit cubit = await buildCubit(initial: expired);

      expect(cubit.state, PairingState.invite(expired));
      await cubit.close();
    });

    test('a new code can be asked for', () async {
      final Partnership fresh = solospace().copyWith(inviteCode: 'NEW123');
      when(() => repository.refreshInviteCode()).thenAnswer((_) async => fresh);
      final PairingCubit cubit = await buildCubit();

      await cubit.refreshCode();

      expect(cubit.state, PairingState.invite(fresh));
      await cubit.close();
    });
  });

  group('entering a code', () {
    test('startEnter and backToInvite switch views', () async {
      final PairingCubit cubit = await buildCubit();

      cubit.startEnter();
      expect(cubit.state, const PairingState.entering());
      cubit.backToInvite();
      expect(cubit.state, PairingState.invite(solospace()));
      await cubit.close();
    });

    test('codeChanged uppercases, strips and caps at six characters', () async {
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('ab-c 123xyz');

      expect(cubit.state, const PairingState.entering(code: 'ABC123'));
      await cubit.close();
    });

    test('a short code is invalid without a join', () async {
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('AB');
      await cubit.submitCode();

      expect(
        cubit.state,
        const PairingState.entering(code: 'AB', errorCode: 'invalid_code'),
      );
      verifyNever(() => join(any(), bringData: any(named: 'bringData')));
      await cubit.close();
    });

    test('a solo space with nothing in it joins straight away', () async {
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('K7M2QX');
      await cubit.submitCode();

      verify(() => join('K7M2QX', bringData: false)).called(1);
      verifyNever(() => solo.flush());
      expect(
        records
            .singleWhere((AnalyticsRecord r) => r.type == 'pairing.connected')
            .props,
        containsPair('role', 'joiner'),
      );
      await cubit.close();
    });

    test('a solo space with data asks what to do with it first', () async {
      when(() => solo.hasData()).thenAnswer((_) async => true);
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('K7M2QX');
      await cubit.submitCode();

      expect(
        cubit.state,
        const PairingState.entering(code: 'K7M2QX', askBring: true),
      );
      verifyNever(() => join(any(), bringData: any(named: 'bringData')));
      await cubit.close();
    });

    test(
      'bringing the data flushes what is unsynced, then joins with it',
      () async {
        final PairingCubit cubit = await buildCubit()
          ..startEnter()
          ..codeChanged('K7M2QX');
        await cubit.confirmJoin(bringData: true);

        verifyInOrder([
          () => solo.flush(),
          () => join('K7M2QX', bringData: true),
        ]);
        expect(
          records
              .singleWhere((AnalyticsRecord r) => r.type == 'pairing.connected')
              .props,
          containsPair('brought_data', true),
        );
        await cubit.close();
      },
    );

    test(
      'starting fresh joins without flushing or bringing anything',
      () async {
        final PairingCubit cubit = await buildCubit()
          ..startEnter()
          ..codeChanged('K7M2QX');
        await cubit.confirmJoin(bringData: false);

        verify(() => join('K7M2QX', bringData: false)).called(1);
        verifyNever(() => solo.flush());
        await cubit.close();
      },
    );

    test(
      'data that cannot be sent first stops the join with a message',
      () async {
        when(() => solo.flush())
            .thenThrow(const PairingFailure('sync_incomplete'));
        final PairingCubit cubit = await buildCubit()
          ..startEnter()
          ..codeChanged('K7M2QX');
        await cubit.confirmJoin(bringData: true);

        expect(
          cubit.state,
          const PairingState.entering(
            code: 'K7M2QX',
            errorCode: 'sync_incomplete',
          ),
        );
        verifyNever(() => join(any(), bringData: any(named: 'bringData')));
        await cubit.close();
      },
    );

    test(
      'a currency mismatch is reported, and starting fresh gets past it',
      () async {
        when(() => join('K7M2QX', bringData: true))
            .thenThrow(const PairingFailure('currency_mismatch'));
        final PairingCubit cubit = await buildCubit()
          ..startEnter()
          ..codeChanged('K7M2QX');
        await cubit.confirmJoin(bringData: true);

        expect(
          cubit.state,
          const PairingState.entering(
            code: 'K7M2QX',
            errorCode: 'currency_mismatch',
          ),
        );
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == 'pairing.join_failed',
              )
              .props,
          containsPair('reason', 'currency_mismatch'),
        );

        await cubit.confirmJoin(bringData: false);
        verify(() => join('K7M2QX', bringData: false)).called(1);
        await cubit.close();
      },
    );

    test('declining the question keeps the code and joins nothing', () async {
      when(() => solo.hasData()).thenAnswer((_) async => true);
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('K7M2QX');
      await cubit.submitCode();
      cubit.cancelBringChoice();

      expect(cubit.state, const PairingState.entering(code: 'K7M2QX'));
      verifyNever(() => join(any(), bringData: any(named: 'bringData')));
      await cubit.close();
    });

    test('a rejected code comes back on the form', () async {
      when(() => join(any(), bringData: any(named: 'bringData')))
          .thenThrow(const PairingFailure('invalid_code'));
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('K7M2QX');
      await cubit.submitCode();

      expect(
        cubit.state,
        const PairingState.entering(code: 'K7M2QX', errorCode: 'invalid_code'),
      );
      await cubit.close();
    });

    test('an unexpected error reads as unknown', () async {
      when(() => join(any(), bringData: any(named: 'bringData')))
          .thenThrow(StateError('boom'));
      final PairingCubit cubit = await buildCubit()
        ..startEnter()
        ..codeChanged('K7M2QX');
      await cubit.submitCode();

      expect(
        cubit.state,
        const PairingState.entering(code: 'K7M2QX', errorCode: 'unknown'),
      );
      await cubit.close();
    });
  });
}
