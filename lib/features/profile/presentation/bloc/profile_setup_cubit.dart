import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/profile_repository.dart';
import 'profile_setup_state.dart';
import '../../../../core/analytics/analytics.dart';

/// Drives [ProfileSetupScreen]. Never navigates itself: on [saved], the
/// screen's `BlocListener` calls `SessionCubit.refreshProfile()`, which
/// re-derives the session state and moves the user on to pairing (also
/// backstopped by [ProfileRepository.watchMine], which the same
/// `SessionCubit` subscribes to independently).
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
      Analytics.track(AnalyticsEvent.profileCompleted);
      emit(const ProfileSetupState.saved());
    } catch (_) {
      emit(const ProfileSetupState.failure(ProfileSetupError.network));
    }
  }
}
