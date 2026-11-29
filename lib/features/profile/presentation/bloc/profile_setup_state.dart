import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_setup_state.freezed.dart';

/// Why [ProfileSetupCubit.save] failed. The screen resolves this to
/// localized text; never shown as a raw string.
enum ProfileSetupError {
  /// The trimmed name was empty.
  empty,

  /// [ProfileRepository](../../domain/repositories/profile_repository.dart)
  /// threw (offline, Supabase error, etc), or the chosen photo could not be
  /// read or uploaded.
  network,
}

enum ProfileSetupStatus { idle, saving, saved, failure }

/// The photo [ProfileSetupCubit] will upload when the user continues.
@freezed
sealed class ProfileSetupPhoto with _$ProfileSetupPhoto {
  /// Taken or chosen by the user and already cropped and downsized.
  const factory ProfileSetupPhoto.picked(Uint8List jpeg) = PickedPhoto;

  /// The https URL of the sign-in provider's photo (Google). Only
  /// downloaded, and then uploaded, once the user continues.
  const factory ProfileSetupPhoto.provider(String url) = ProviderPhoto;
}

/// UI state for [ProfileSetupCubit], matching `ProfileSetup.dc.html`.
/// [error] is set while [status] is [ProfileSetupStatus.failure]; [photo]
/// is `null` when the user goes on without one.
@freezed
abstract class ProfileSetupState with _$ProfileSetupState {
  const factory ProfileSetupState({
    @Default(ProfileSetupStatus.idle) ProfileSetupStatus status,
    ProfileSetupError? error,
    ProfileSetupPhoto? photo,
  }) = _ProfileSetupState;
}
