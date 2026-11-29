import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../data/avatar_photo_source.dart';
import '../../domain/repositories/profile_repository.dart';

enum ProfilePhotoStatus { idle, working, failure }

/// Changes or removes the signed-in user's profile photo from Settings.
/// The new photo reaches every avatar through the mirrored profile row,
/// so this only reports whether the change is under way or failed.
@injectable
class ProfilePhotoCubit extends Cubit<ProfilePhotoStatus> {
  ProfilePhotoCubit(this._repository, this._photos)
    : super(ProfilePhotoStatus.idle);

  final ProfileRepository _repository;
  final AvatarPhotoSource _photos;

  /// Takes or chooses a photo and makes it the profile photo. Cancelling
  /// the picker changes nothing.
  Future<void> change(ImageSource source) => _run(() async {
    final Uint8List? jpeg = await _photos.pick(source);
    if (jpeg != null) await _repository.setAvatar(jpeg);
  });

  Future<void> remove() => _run(_repository.removeAvatar);

  Future<void> _run(Future<void> Function() action) async {
    // Always a change of state, so two failures in a row both notify.
    emit(ProfilePhotoStatus.working);
    try {
      await action();
      emit(ProfilePhotoStatus.idle);
    } catch (_) {
      emit(ProfilePhotoStatus.failure);
    }
  }
}
