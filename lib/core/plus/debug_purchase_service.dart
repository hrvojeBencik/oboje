import 'package:flutter/foundation.dart';

import 'plus_access.dart';
import 'purchase_service.dart';

/// Debug builds only: a pretend store with fixed prices whose purchase and
/// restore grant Plus locally through [PlusAccess.debugGrant]. Opened from
/// the debug screen so the gates and the paywall can be tried end to end.
/// Never registered in DI; in release builds it offers and grants nothing.
class DebugPurchaseService implements PurchaseService {
  DebugPurchaseService(this._access);

  final PlusAccess _access;

  @override
  bool get isAvailable => kDebugMode;

  @override
  Future<List<PlusOffering>> offerings() async => !kDebugMode
      ? const <PlusOffering>[]
      : const <PlusOffering>[
          PlusOffering(
            productId: PlusProducts.yearly,
            price: '€29.99',
            trialEligible: true,
          ),
          PlusOffering(
            productId: PlusProducts.monthly,
            price: '€3.99',
            trialEligible: true,
          ),
        ];

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    if (!kDebugMode) return PurchaseOutcome.unavailable;
    _access.debugGrant = true;
    return PurchaseOutcome.success;
  }

  @override
  Future<PurchaseOutcome> restore() async {
    if (!kDebugMode) return PurchaseOutcome.unavailable;
    _access.debugGrant = true;
    return PurchaseOutcome.success;
  }
}
