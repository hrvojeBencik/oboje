import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../data/avatar_photo_source.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_setup_state.dart';

/// Drives [ProfileSetupScreen]. Never navigates itself: on
/// [ProfileSetupStatus.saved], the screen's `BlocListener` calls
/// `SessionCubit.refreshProfile()`, which re-derives the session state and
/// moves the user on to pairing (also backstopped by
/// [ProfileRepository.watchMine], which the same `SessionCubit` subscribes
/// to independently).
///
/// The photo is optional. It starts as the sign-in provider's photo when
/// there is one (Google); the user can swap or drop it. Nothing is
/// uploaded until [save].
@injectable
class ProfileSetupCubit extends Cubit<ProfileSetupState> {
  ProfileSetupCubit(this._repository, this._photos, AuthRepository auth)
    : super(
        ProfileSetupState(
          photo: switch (auth.currentUser?.avatarUrl) {
            final String url => ProfileSetupPhoto.provider(url),
            null => null,
          },
        ),
      );

  final ProfileRepository _repository;
  final AvatarPhotoSource _photos;

  /// Lets the user take or choose the photo. Cancelling changes nothing.
  Future<void> pickPhoto(ImageSource source) async {
    try {
      final Uint8List? jpeg = await _photos.pick(source);
      if (jpeg == null) return;
      emit(
        state.copyWith(
          status: ProfileSetupStatus.idle,
          error: null,
          photo: ProfileSetupPhoto.picked(jpeg),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileSetupStatus.failure,
          error: ProfileSetupError.network,
        ),
      );
    }
  }

  void removePhoto() => emit(state.copyWith(photo: null));

  Future<void> save(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          status: ProfileSetupStatus.failure,
          error: ProfileSetupError.empty,
        ),
      );
      return;
    }
    emit(state.copyWith(status: ProfileSetupStatus.saving, error: null));
    try {
      final Uint8List? jpeg = await _photoToUpload();
      if (jpeg != null) await _repository.setAvatar(jpeg);
      await _repository.updateDisplayName(trimmed);
      Analytics.track(AnalyticsEvent.profileCompleted);
      emit(state.copyWith(status: ProfileSetupStatus.saved));
    } catch (_) {
      emit(
        state.copyWith(
          status: ProfileSetupStatus.failure,
          error: ProfileSetupError.network,
        ),
      );
    }
  }

  /// The bytes to upload, or `null` to go on without a photo. The
  /// provider's photo is a courtesy: when it cannot be fetched the user
  /// continues without it rather than being stopped.
  Future<Uint8List?> _photoToUpload() async {
    switch (state.photo) {
      case PickedPhoto(:final Uint8List jpeg):
        return jpeg;
      case ProviderPhoto(:final String url):
        try {
          return await _photos.fetch(url);
        } catch (_) {
          return null;
        }
      case null:
        return null;
    }
  }
}
