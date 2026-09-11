import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_setup_state.freezed.dart';

/// UI state for [ProfileSetupCubit], matching `ProfileSetup.dc.html`.
@freezed
sealed class ProfileSetupState with _$ProfileSetupState {
  const factory ProfileSetupState.idle() = ProfileSetupIdle;
  const factory ProfileSetupState.saving() = ProfileSetupSaving;
  const factory ProfileSetupState.saved() = ProfileSetupSaved;
  const factory ProfileSetupState.failure(String message) =
      ProfileSetupFailureState;
}
