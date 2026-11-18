import 'package:injectable/injectable.dart';

import 'purchase_service.dart';

/// Used until a store is connected: nothing is for sale yet.
@LazySingleton(as: PurchaseService)
class NoopPurchaseService implements PurchaseService {
  @override
  bool get isAvailable => false;

  @override
  Future<List<PlusOffering>> offerings() async => const <PlusOffering>[];

  @override
  Future<PurchaseOutcome> purchase(String productId) async =>
      PurchaseOutcome.unavailable;

  @override
  Future<PurchaseOutcome> restore() async => PurchaseOutcome.unavailable;
}
