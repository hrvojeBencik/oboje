import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/partnership.dart';

part 'pairing_state.freezed.dart';

/// UI state for [PairingCubit], matching `PairingGenerate.dc.html` /
/// `PairingEnter.dc.html`. Cubits have no [BuildContext], so error states
/// carry a raw failure code (see
/// [PairingFailure](../../domain/repositories/partnership_repository.dart))
/// instead of a message string; the screen resolves it to text via
/// `pairingErrorMessage`.
@freezed
sealed class PairingState with _$PairingState {
  /// Two cards: generate a code, or enter one. [hasArchived] is a
  /// one-shot `PartnershipDao.hasArchivedForUser` read, `false` until it
  /// resolves (or when there's genuinely no archived partnership); drives
  /// the "previous partnership is archived" caption on
  /// `PairingChooseView`.
  const factory PairingState.choose({@Default(false) bool hasArchived}) =
      PairingChoose;

  /// `create_partnership` is in flight.
  const factory PairingState.generating() = PairingGenerating;

  /// A code was generated; [pending] is shown until the partner joins (the
  /// realtime row flipping to `active` moves the caller on, via
  /// `SessionCubit` reacting to `PartnershipRepository.watchCurrent()`).
  const factory PairingState.waiting(Partnership pending) = PairingWaiting;

  /// The partner joined the code this caller generated. [partnerName] is the
  /// partner's first name, empty when their profile is not known locally
  /// yet. The screen shows a short celebration; `SessionNavigator` holds
  /// the move to Home for the same duration (`PairingCubit.connectedHold`).
  const factory PairingState.connected({@Default('') String partnerName}) =
      PairingConnected;

  /// Entering a partner's code. [code] is always 0-6 uppercase
  /// alphanumeric characters. [errorCode] is a [PairingFailure.code] (or a
  /// local validation code), cleared on every edit.
  const factory PairingState.entering({
    @Default('') String code,
    String? errorCode,
    @Default(false) bool submitting,
  }) = PairingEntering;

  /// An unrecoverable failure while generating a code. [code] is a
  /// [PairingFailure.code] (or `'unknown'`), resolved to text by the
  /// screen.
  const factory PairingState.failure(String code) = PairingFailureState;
}
