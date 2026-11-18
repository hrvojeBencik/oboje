import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/plus/purchase_service.dart';
import 'paywall_state.dart';

/// Drives the paywall: the plans from the [PurchaseService], which one is
/// selected, and the outcome of a purchase or restore. It never grants
/// Plus itself; the entitlement arrives through the partnership row.
class PaywallCubit extends Cubit<PaywallState> {
  PaywallCubit(this._service) : super(const PaywallState());

  final PurchaseService _service;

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
    final PurchaseOutcome outcome = await _run(
      () => _service.purchase(state.selected),
    );
    if (isClosed) return;
    emit(
      state.copyWith(
        busy: false,
        purchased: outcome == PurchaseOutcome.success,
        notice: switch (outcome) {
          PurchaseOutcome.success || PurchaseOutcome.cancelled => null,
          PurchaseOutcome.unavailable => PaywallNotice.unavailable,
          PurchaseOutcome.nothingToRestore ||
          PurchaseOutcome.failed => PaywallNotice.failed,
        },
      ),
    );
  }

  Future<void> restore() async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, notice: null));
    final PurchaseOutcome outcome = await _run(_service.restore);
    if (isClosed) return;
    emit(
      state.copyWith(
        busy: false,
        notice: switch (outcome) {
          PurchaseOutcome.success => PaywallNotice.restored,
          PurchaseOutcome.nothingToRestore => PaywallNotice.nothingToRestore,
          PurchaseOutcome.unavailable => PaywallNotice.unavailable,
          PurchaseOutcome.cancelled => null,
          PurchaseOutcome.failed => PaywallNotice.failed,
        },
      ),
    );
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
