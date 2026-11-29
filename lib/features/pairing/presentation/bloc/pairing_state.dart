import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/partnership.dart';

part 'pairing_state.freezed.dart';

/// UI state for [PairingCubit], the invite screen of a solo space. Cubits
/// have no [BuildContext], so error states carry a raw failure code (see
/// [PairingFailure](../../domain/repositories/partnership_repository.dart))
/// instead of a message string; the screen resolves it to text via
/// `pairingErrorMessage`.
@freezed
sealed class PairingState with _$PairingState {
  /// The caller's solo space has not been read yet.
  const factory PairingState.loading() = PairingLoading;

  /// The invite: [space]'s code to share with the partner. [refreshing]
  /// while a new code is being issued (the shown one expired, or the user
  /// asked for another).
  const factory PairingState.invite(
    Partnership space, {
    @Default(false) bool refreshing,
  }) = PairingInvite;

  /// Entering a partner's code. [code] is always 0-6 uppercase
  /// alphanumeric characters. [errorCode] is a [PairingFailure.code] (or a
  /// local validation code), cleared on every edit. [askBring] is set when
  /// the caller's own space holds data: the screen asks whether to bring it
  /// along and answers through `PairingCubit.confirmJoin`.
  const factory PairingState.entering({
    @Default('') String code,
    String? errorCode,
    @Default(false) bool submitting,
    @Default(false) bool askBring,
  }) = PairingEntering;
}
