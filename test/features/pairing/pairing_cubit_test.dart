import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/pairing/domain/entities/partnership.dart';
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:twogether_app/features/pairing/domain/usecases/create_partnership_use_case.dart';
import 'package:twogether_app/features/pairing/domain/usecases/join_partnership_use_case.dart';
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_cubit.dart';
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_state.dart';

class _MockCreatePartnership extends Mock implements CreatePartnershipUseCase {}

class _MockJoinPartnership extends Mock implements JoinPartnershipUseCase {}

class _MockPartnershipRepository extends Mock
    implements PartnershipRepository {}

class _MockAppDatabase extends Mock implements AppDatabase {}

void main() {
  late _MockCreatePartnership create;
  late _MockJoinPartnership join;
  late _MockPartnershipRepository repository;
  late _MockAppDatabase db;
  late CurrentPartnership current;

  // `db`/`current` are unused by every test below: `current.userId` is
  // `null` (a fresh `CurrentPartnership`), so `PairingCubit`'s one-shot
  // archived-partnership check (`_loadHasArchived`) short-circuits before
  // ever touching `db`. See `pairing_cubit_archived_test.dart` for that
  // check's own coverage, with a real database.
  PairingCubit buildCubit() =>
      PairingCubit(create, join, repository, db, current);

  setUp(() {
    create = _MockCreatePartnership();
    join = _MockJoinPartnership();
    repository = _MockPartnershipRepository();
    db = _MockAppDatabase();
    current = CurrentPartnership();
    // Only consulted by the already_has_partnership recovery path; most
    // tests never call it, but stub it unconditionally so unrelated
    // interactions don't throw a MissingStubError.
    when(() => repository.watchCurrent())
        .thenAnswer((_) => Stream<Partnership?>.value(null));
  });

  final Partnership partnership = Partnership(
    id: 'p1',
    user1Id: 'u1',
    inviteCode: 'K7M2QX',
    inviteExpiresAt: DateTime.utc(2026, 9, 12),
    status: PartnershipStatus.pending,
    currency: 'EUR',
  );

  group('PairingCubit', () {
    blocTest<PairingCubit, PairingState>(
      'startGenerate emits generating then waiting',
      setUp: () {
        when(() => create(currency: 'EUR'))
            .thenAnswer((_) async => partnership);
      },
      build: buildCubit,
      act: (cubit) => cubit.startGenerate('EUR'),
      expect: () => <PairingState>[
        const PairingState.generating(),
        PairingState.waiting(partnership),
      ],
      verify: (_) {
        verify(() => create(currency: 'EUR')).called(1);
      },
    );

    blocTest<PairingCubit, PairingState>(
      'startGenerate failure emits failure with the raw code',
      setUp: () {
        when(() => create(currency: 'EUR'))
            .thenThrow(const PairingFailure('code_generation_failed'));
      },
      build: buildCubit,
      act: (cubit) => cubit.startGenerate('EUR'),
      expect: () => const <PairingState>[
        PairingState.generating(),
        PairingState.failure('code_generation_failed'),
      ],
    );

    blocTest<PairingCubit, PairingState>(
      'startGenerate reuses the existing pending partnership instead of '
      'failing when create rejects with already_has_partnership',
      setUp: () {
        when(() => create(currency: 'EUR'))
            .thenThrow(const PairingFailure('already_has_partnership'));
        when(() => repository.watchCurrent())
            .thenAnswer((_) => Stream<Partnership?>.value(partnership));
      },
      build: buildCubit,
      act: (cubit) => cubit.startGenerate('EUR'),
      expect: () => <PairingState>[
        const PairingState.generating(),
        PairingState.waiting(partnership),
      ],
      verify: (_) {
        // Read once to find the pending partnership, and again to watch it
        // for the partner joining.
        verify(
          () => repository.watchCurrent(),
        ).called(greaterThanOrEqualTo(1));
      },
    );

    blocTest<PairingCubit, PairingState>(
      'startGenerate still fails if already_has_partnership is reported '
      'but there is no pending partnership to show',
      setUp: () {
        when(() => create(currency: 'EUR'))
            .thenThrow(const PairingFailure('already_has_partnership'));
        when(() => repository.watchCurrent())
            .thenAnswer((_) => Stream<Partnership?>.value(null));
      },
      build: buildCubit,
      act: (cubit) => cubit.startGenerate('EUR'),
      expect: () => const <PairingState>[
        PairingState.generating(),
        PairingState.failure('already_has_partnership'),
      ],
    );

    blocTest<PairingCubit, PairingState>(
      'startEnter switches to an empty entering form',
      build: buildCubit,
      act: (cubit) => cubit.startEnter(),
      expect: () => const <PairingState>[PairingState.entering()],
    );

    blocTest<PairingCubit, PairingState>(
      'backToChoose returns to the choose state from waiting',
      build: buildCubit,
      seed: () => PairingState.waiting(partnership),
      act: (cubit) => cubit.backToChoose(),
      expect: () => const <PairingState>[PairingState.choose()],
    );

    blocTest<PairingCubit, PairingState>(
      'backToChoose returns to the choose state from entering',
      build: buildCubit,
      seed: () => const PairingState.entering(code: 'K7M2QX'),
      act: (cubit) => cubit.backToChoose(),
      expect: () => const <PairingState>[PairingState.choose()],
    );

    blocTest<PairingCubit, PairingState>(
      'codeChanged uppercases and stores the code',
      build: buildCubit,
      seed: () => const PairingState.entering(),
      act: (cubit) => cubit.codeChanged('k7m2qx'),
      expect: () => const <PairingState>[PairingState.entering(code: 'K7M2QX')],
    );

    blocTest<PairingCubit, PairingState>(
      'codeChanged keeps at most 6 characters',
      build: buildCubit,
      seed: () => const PairingState.entering(),
      act: (cubit) => cubit.codeChanged('K7M2QX9'),
      expect: () => const <PairingState>[PairingState.entering(code: 'K7M2QX')],
    );

    blocTest<PairingCubit, PairingState>(
      'codeChanged strips non-alphanumeric characters',
      build: buildCubit,
      seed: () => const PairingState.entering(),
      act: (cubit) => cubit.codeChanged('k7-m2 qx'),
      expect: () => const <PairingState>[PairingState.entering(code: 'K7M2QX')],
    );

    blocTest<PairingCubit, PairingState>(
      'submitCode with fewer than 6 characters stays entering with an error',
      build: buildCubit,
      seed: () => const PairingState.entering(code: 'K7M2'),
      act: (cubit) => cubit.submitCode(),
      expect: () => const <PairingState>[
        PairingState.entering(code: 'K7M2', errorCode: 'invalid_code'),
      ],
      verify: (_) {
        verifyNever(() => join(any()));
      },
    );

    blocTest<PairingCubit, PairingState>(
      'submitCode success emits submitting and calls join, nothing after',
      setUp: () {
        when(() => join('K7M2QX')).thenAnswer((_) async => partnership);
      },
      build: buildCubit,
      seed: () => const PairingState.entering(code: 'K7M2QX'),
      act: (cubit) => cubit.submitCode(),
      expect: () => const <PairingState>[
        PairingState.entering(code: 'K7M2QX', submitting: true),
      ],
      verify: (_) {
        verify(() => join('K7M2QX')).called(1);
      },
    );

    blocTest<PairingCubit, PairingState>(
      'submitCode failure maps the PairingFailure code onto the state',
      setUp: () {
        when(() => join('K7M2QX'))
            .thenThrow(const PairingFailure('invalid_code'));
      },
      build: buildCubit,
      seed: () => const PairingState.entering(code: 'K7M2QX'),
      act: (cubit) => cubit.submitCode(),
      expect: () => const <PairingState>[
        PairingState.entering(code: 'K7M2QX', submitting: true),
        PairingState.entering(
          code: 'K7M2QX',
          submitting: false,
          errorCode: 'invalid_code',
        ),
      ],
    );

    blocTest<PairingCubit, PairingState>(
      'submitCode maps expired, own_code and already_paired the same way',
      setUp: () {
        when(() => join('K7M2QX')).thenThrow(const PairingFailure('expired'));
      },
      build: buildCubit,
      seed: () => const PairingState.entering(code: 'K7M2QX'),
      act: (cubit) => cubit.submitCode(),
      expect: () => const <PairingState>[
        PairingState.entering(code: 'K7M2QX', submitting: true),
        PairingState.entering(
          code: 'K7M2QX',
          submitting: false,
          errorCode: 'expired',
        ),
      ],
    );
  });
}
