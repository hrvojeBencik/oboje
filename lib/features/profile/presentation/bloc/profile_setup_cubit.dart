import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/profile_repository.dart';
import 'profile_setup_state.dart';

/// Drives [ProfileSetupScreen]. Never navigates: once
/// [ProfileRepository.watchMine] reflects the saved name, `SessionCubit`
/// (Task 6) moves the user on to pairing.
@injectable
class ProfileSetupCubit extends Cubit<ProfileSetupState> {
  ProfileSetupCubit(this._repository) : super(const ProfileSetupState.idle());

  final ProfileRepository _repository;

  Future<void> save(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      emit(const ProfileSetupState.failure(ProfileSetupError.empty));
      return;
    }
    emit(const ProfileSetupState.saving());
    try {
      await _repository.updateDisplayName(trimmed);
      emit(const ProfileSetupState.saved());
    } catch (_) {
      emit(const ProfileSetupState.failure(ProfileSetupError.network));
    }
  }
}
