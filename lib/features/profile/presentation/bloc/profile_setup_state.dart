import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_setup_state.freezed.dart';

/// Why [ProfileSetupCubit.save] failed. The screen resolves this to
/// localized text; never shown as a raw string.
enum ProfileSetupError {
  /// The trimmed name was empty.
  empty,

  /// [ProfileRepository](../../domain/repositories/profile_repository.dart)
  /// threw (offline, Supabase error, etc).
  network,
}

/// UI state for [ProfileSetupCubit], matching `ProfileSetup.dc.html`.
@freezed
sealed class ProfileSetupState with _$ProfileSetupState {
  const factory ProfileSetupState.idle() = ProfileSetupIdle;
  const factory ProfileSetupState.saving() = ProfileSetupSaving;
  const factory ProfileSetupState.saved() = ProfileSetupSaved;
  const factory ProfileSetupState.failure(ProfileSetupError error) =
      ProfileSetupFailureState;
}
