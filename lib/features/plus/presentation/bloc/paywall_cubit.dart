import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/plus/purchase_service.dart';
import 'paywall_state.dart';

/// Drives the paywall: the plans from the [PurchaseService], which one is
/// selected, and the outcome of a purchase or restore. It never grants
/// Plus itself; the entitlement arrives through the partnership row.
class PaywallCubit extends Cubit<PaywallState> {
  PaywallCubit(this._service, {this.feature}) : super(const PaywallState());

  final PurchaseService _service;

  /// The feature whose gate opened the paywall, or `null` for a general open.
  final PlusFeature? feature;

  Future<void> load() async {
    if (!_service.isAvailable) {
      emit(state.copyWith(loading: false, available: false));
      return;
    }
    try {
      final List<PlusOffering> offerings = await _service.offerings();
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          available: offerings.isNotEmpty,
          offerings: offerings,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          available: false,
          notice: PaywallNotice.failed,
        ),
      );
    }
  }

  void select(String productId) =>
      emit(state.copyWith(selected: productId, notice: null));

  /// The store price for [productId], or `null` before/without a store.
  String? priceOf(String productId) {
    for (final PlusOffering o in state.offerings) {
      if (o.productId == productId) return o.price;
    }
    return null;
  }

  Future<void> purchase() async {
    if (!state.available || state.busy) return;
    emit(state.copyWith(busy: true, notice: null));
    final String product = state.selected;
    final String featureName = feature?.name ?? 'none';
    Analytics.track(
      AnalyticsEvent.purchaseStarted,
      props: <String, Object?>{'product': product, 'feature': featureName},
    );
    final PurchaseOutcome outcome = await _run(
      () => _service.purchase(product),
    );
    Analytics.track(
      AnalyticsEvent.purchaseResult,
      props: <String, Object?>{
        'product': product,
        'outcome': outcome.name,
        'feature': featureName,
      },
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        busy: false,
        purchased: outcome == PurchaseOutcome.success,
        notice: switch (outcome) {
          PurchaseOutcome.success || PurchaseOutcome.cancelled => null,
          PurchaseOutcome.nothingToRestore => PaywallNotice.failed,
          _ => _errorNotice(outcome),
        },
      ),
    );
  }

  Future<void> restore() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, notice: null));
    final PurchaseOutcome outcome = await _run(_service.restore);
    Analytics.track(
      AnalyticsEvent.restoreResult,
      props: <String, Object?>{'outcome': outcome.name},
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        busy: false,
        notice: switch (outcome) {
          PurchaseOutcome.success => PaywallNotice.restored,
          PurchaseOutcome.nothingToRestore => PaywallNotice.nothingToRestore,
          PurchaseOutcome.cancelled => null,
          _ => _errorNotice(outcome),
        },
      ),
    );
  }

  PaywallNotice _errorNotice(PurchaseOutcome outcome) => switch (outcome) {
    PurchaseOutcome.unavailable => PaywallNotice.unavailable,
    PurchaseOutcome.network => PaywallNotice.network,
    PurchaseOutcome.notAllowed => PaywallNotice.notAllowed,
    PurchaseOutcome.pending => PaywallNotice.pending,
    _ => PaywallNotice.failed,
  };

  /// Whether the selected plan starts with a free trial for this buyer
  /// (false before the store answered).
  bool get selectedHasTrial {
    for (final PlusOffering o in state.offerings) {
      if (o.productId == state.selected) return o.trialEligible;
    }
    return false;
  }

  Future<PurchaseOutcome> _run(
    Future<PurchaseOutcome> Function() action,
  ) async {
    try {
      return await action();
    } on Object {
      return PurchaseOutcome.failed;
    }
  }
}
