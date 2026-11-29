import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/profile/data/avatar_photo_source.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/profile/presentation/bloc/profile_setup_cubit.dart';
import 'package:oboje_app/features/profile/presentation/bloc/profile_setup_state.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockAvatarPhotoSource extends Mock implements AvatarPhotoSource {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockProfileRepository repository;
  late _MockAvatarPhotoSource photos;
  late _MockAuthRepository auth;
  final Uint8List jpeg = Uint8List.fromList(<int>[1, 2, 3]);

  ProfileSetupCubit buildCubit() => ProfileSetupCubit(repository, photos, auth);

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(ImageSource.gallery);
  });

  setUp(() {
    repository = _MockProfileRepository();
    photos = _MockAvatarPhotoSource();
    auth = _MockAuthRepository();
    when(() => auth.currentUser).thenReturn(null);
    when(() => repository.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => repository.setAvatar(any())).thenAnswer((_) async {});
  });

  group('save', () {
    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'with a valid name and no photo saves just the name',
      build: buildCubit,
      act: (cubit) => cubit.save('Mia'),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState(status: ProfileSetupStatus.saving),
        ProfileSetupState(status: ProfileSetupStatus.saved),
      ],
      verify: (_) {
        verify(() => repository.updateDisplayName('Mia')).called(1);
        verifyNever(() => repository.setAvatar(any()));
      },
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'a whitespace-only name fails without touching the repository',
      build: buildCubit,
      act: (cubit) => cubit.save('  '),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState(
          status: ProfileSetupStatus.failure,
          error: ProfileSetupError.empty,
        ),
      ],
      verify: (_) {
        verifyNever(() => repository.updateDisplayName(any()));
        verifyNever(() => repository.setAvatar(any()));
      },
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'the repository throwing fails with network',
      setUp: () =>
          when(() => repository.updateDisplayName(any()))
              .thenThrow(Exception('boom')),
      build: buildCubit,
      act: (cubit) => cubit.save('Mia'),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState(status: ProfileSetupStatus.saving),
        ProfileSetupState(
          status: ProfileSetupStatus.failure,
          error: ProfileSetupError.network,
        ),
      ],
    );
  });

  group('photo', () {
    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'a picked photo is held until save, then uploaded before the name',
      setUp: () =>
          when(() => photos.pick(ImageSource.gallery))
              .thenAnswer((_) async => jpeg),
      build: buildCubit,
      act: (cubit) async {
        await cubit.pickPhoto(ImageSource.gallery);
        verifyNever(() => repository.setAvatar(any()));
        await cubit.save('Mia');
      },
      expect: () => <ProfileSetupState>[
        ProfileSetupState(photo: ProfileSetupPhoto.picked(jpeg)),
        ProfileSetupState(
          status: ProfileSetupStatus.saving,
          photo: ProfileSetupPhoto.picked(jpeg),
        ),
        ProfileSetupState(
          status: ProfileSetupStatus.saved,
          photo: ProfileSetupPhoto.picked(jpeg),
        ),
      ],
      verify: (_) {
        verifyInOrder(<void Function()>[
          () => repository.setAvatar(jpeg),
          () => repository.updateDisplayName('Mia'),
        ]);
      },
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'cancelling the picker changes nothing',
      setUp: () => when(() => photos.pick(any())).thenAnswer((_) async => null),
      build: buildCubit,
      act: (cubit) => cubit.pickPhoto(ImageSource.camera),
      expect: () => const <ProfileSetupState>[],
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'a photo that cannot be read fails and keeps the previous one',
      setUp: () =>
          when(() => photos.pick(any())).thenThrow(const FormatException()),
      build: buildCubit,
      act: (cubit) => cubit.pickPhoto(ImageSource.gallery),
      expect: () => const <ProfileSetupState>[
        ProfileSetupState(
          status: ProfileSetupStatus.failure,
          error: ProfileSetupError.network,
        ),
      ],
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'removing the photo means saving only the name',
      setUp: () => when(() => photos.pick(any())).thenAnswer((_) async => jpeg),
      build: buildCubit,
      act: (cubit) async {
        await cubit.pickPhoto(ImageSource.gallery);
        cubit.removePhoto();
        await cubit.save('Mia');
      },
      verify: (cubit) {
        expect(cubit.state.photo, isNull);
        verifyNever(() => repository.setAvatar(any()));
      },
    );

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'a failing upload fails the save and does not write the name',
      setUp: () {
        when(() => photos.pick(any())).thenAnswer((_) async => jpeg);
        when(() => repository.setAvatar(any())).thenThrow(Exception('offline'));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.pickPhoto(ImageSource.gallery);
        await cubit.save('Mia');
      },
      verify: (cubit) {
        expect(cubit.state.status, ProfileSetupStatus.failure);
        expect(cubit.state.error, ProfileSetupError.network);
        verifyNever(() => repository.updateDisplayName(any()));
      },
    );
  });

  group('provider photo', () {
    const String url = 'https://lh3.googleusercontent.com/a/x=s512-c';

    setUp(() {
      when(() => auth.currentUser)
          .thenReturn(const AuthUser(id: 'u', email: 'a@b.c', avatarUrl: url));
    });

    test('is preselected without downloading anything', () {
      final ProfileSetupCubit cubit = buildCubit();

      expect(cubit.state.photo, const ProfileSetupPhoto.provider(url));
      verifyNever(() => photos.fetch(any()));
    });

    test('is downloaded and uploaded only when the user continues', () async {
      when(() => photos.fetch(url)).thenAnswer((_) async => jpeg);
      final ProfileSetupCubit cubit = buildCubit();

      await cubit.save('Mia');

      verify(() => photos.fetch(url)).called(1);
      verify(() => repository.setAvatar(jpeg)).called(1);
      expect(cubit.state.status, ProfileSetupStatus.saved);
    });

    test('can be removed, so nothing is downloaded', () async {
      final ProfileSetupCubit cubit = buildCubit()..removePhoto();

      await cubit.save('Mia');

      verifyNever(() => photos.fetch(any()));
      verifyNever(() => repository.setAvatar(any()));
      expect(cubit.state.status, ProfileSetupStatus.saved);
    });

    test('failing to download does not stop the user continuing', () async {
      when(() => photos.fetch(url)).thenThrow(Exception('offline'));
      final ProfileSetupCubit cubit = buildCubit();

      await cubit.save('Mia');

      verifyNever(() => repository.setAvatar(any()));
      verify(() => repository.updateDisplayName('Mia')).called(1);
      expect(cubit.state.status, ProfileSetupStatus.saved);
    });

    test('a picked photo replaces it', () async {
      when(() => photos.pick(any())).thenAnswer((_) async => jpeg);
      final ProfileSetupCubit cubit = buildCubit();

      await cubit.pickPhoto(ImageSource.camera);
      await cubit.save('Mia');

      verifyNever(() => photos.fetch(any()));
      verify(() => repository.setAvatar(jpeg)).called(1);
    });
  });
}
