import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/plus/purchase_service.dart';

part 'paywall_state.freezed.dart';

/// A calm one-line message under the plans.
enum PaywallNotice {
  unavailable,
  restored,
  nothingToRestore,
  network,
  notAllowed,
  pending,
  failed,
}

/// UI state for `PaywallCubit`.
@freezed
abstract class PaywallState with _$PaywallState {
  const factory PaywallState({
    /// Still asking the store for its plans.
    @Default(true) bool loading,

    /// Whether purchasing works in this build; false shows "Coming soon".
    @Default(false) bool available,
    @Default(<PlusOffering>[]) List<PlusOffering> offerings,

    /// The chosen plan's product id; yearly is preselected.
    @Default(PlusProducts.yearly) String selected,

    /// A purchase or restore is in flight.
    @Default(false) bool busy,
    PaywallNotice? notice,

    /// A purchase succeeded; the sheet closes.
    @Default(false) bool purchased,
  }) = _PaywallState;
}
