import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/features/profile/data/avatar_photo_source.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/profile/presentation/bloc/profile_photo_cubit.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockAvatarPhotoSource extends Mock implements AvatarPhotoSource {}

void main() {
  late _MockProfileRepository repository;
  late _MockAvatarPhotoSource photos;
  final Uint8List jpeg = Uint8List.fromList(<int>[1, 2, 3]);

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(ImageSource.gallery);
  });

  setUp(() {
    repository = _MockProfileRepository();
    photos = _MockAvatarPhotoSource();
    when(() => repository.setAvatar(any())).thenAnswer((_) async {});
    when(() => repository.removeAvatar()).thenAnswer((_) async {});
  });

  ProfilePhotoCubit build() => ProfilePhotoCubit(repository, photos);

  blocTest<ProfilePhotoCubit, ProfilePhotoStatus>(
    'change uploads the picked photo',
    setUp: () =>
        when(() => photos.pick(ImageSource.camera))
            .thenAnswer((_) async => jpeg),
    build: build,
    act: (cubit) => cubit.change(ImageSource.camera),
    expect: () => const <ProfilePhotoStatus>[
      ProfilePhotoStatus.working,
      ProfilePhotoStatus.idle,
    ],
    verify: (_) => verify(() => repository.setAvatar(jpeg)).called(1),
  );

  blocTest<ProfilePhotoCubit, ProfilePhotoStatus>(
    'cancelling the picker uploads nothing',
    setUp: () => when(() => photos.pick(any())).thenAnswer((_) async => null),
    build: build,
    act: (cubit) => cubit.change(ImageSource.gallery),
    expect: () => const <ProfilePhotoStatus>[
      ProfilePhotoStatus.working,
      ProfilePhotoStatus.idle,
    ],
    verify: (_) => verifyNever(() => repository.setAvatar(any())),
  );

  blocTest<ProfilePhotoCubit, ProfilePhotoStatus>(
    'a failing upload ends in failure, and a retry can fail again',
    setUp: () {
      when(() => photos.pick(any())).thenAnswer((_) async => jpeg);
      when(() => repository.setAvatar(any())).thenThrow(Exception('offline'));
    },
    build: build,
    act: (cubit) async {
      await cubit.change(ImageSource.gallery);
      await cubit.change(ImageSource.gallery);
    },
    expect: () => const <ProfilePhotoStatus>[
      ProfilePhotoStatus.working,
      ProfilePhotoStatus.failure,
      ProfilePhotoStatus.working,
      ProfilePhotoStatus.failure,
    ],
  );

  blocTest<ProfilePhotoCubit, ProfilePhotoStatus>(
    'remove clears the photo',
    build: build,
    act: (cubit) => cubit.remove(),
    expect: () => const <ProfilePhotoStatus>[
      ProfilePhotoStatus.working,
      ProfilePhotoStatus.idle,
    ],
    verify: (_) => verify(() => repository.removeAvatar()).called(1),
  );

  blocTest<ProfilePhotoCubit, ProfilePhotoStatus>(
    'a failing remove ends in failure',
    setUp: () =>
        when(() => repository.removeAvatar()).thenThrow(Exception('x')),
    build: build,
    act: (cubit) => cubit.remove(),
    expect: () => const <ProfilePhotoStatus>[
      ProfilePhotoStatus.working,
      ProfilePhotoStatus.failure,
    ],
  );
}
