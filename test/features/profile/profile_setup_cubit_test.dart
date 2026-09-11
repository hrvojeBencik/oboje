import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:twogether_app/features/profile/presentation/bloc/profile_setup_cubit.dart';
import 'package:twogether_app/features/profile/presentation/bloc/profile_setup_state.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late _MockProfileRepository repository;

  ProfileSetupCubit buildCubit() => ProfileSetupCubit(repository);

  setUp(() {
    repository = _MockProfileRepository();
  });

  group('ProfileSetupCubit', () {
    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'save with a valid name emits saving then saved',
      setUp: () {
        when(() => repository.updateDisplayName(any()))
            .thenAnswer((_) async {});
      },
      build: buildCubit,
      act: (cubit) => cubit.save('Mia'),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState.saving(),
        ProfileSetupState.saved(),
      ],
      verify: (_) {
        verify(() => repository.updateDisplayName('Mia')).called(1);
      },
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'save with a whitespace-only name emits failure(empty) without '
      'calling the repository',
      build: buildCubit,
      act: (cubit) => cubit.save('  '),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState.failure(ProfileSetupError.empty),
      ],
      verify: (_) {
        verifyNever(() => repository.updateDisplayName(any()));
      },
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'repository throwing emits saving then failure(network)',
      setUp: () {
        when(() => repository.updateDisplayName(any()))
            .thenThrow(Exception('boom'));
      },
      build: buildCubit,
      act: (cubit) => cubit.save('Mia'),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState.saving(),
        ProfileSetupState.failure(ProfileSetupError.network),
      ],
    );
  });
}
