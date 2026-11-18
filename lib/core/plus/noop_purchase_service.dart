import 'package:injectable/injectable.dart';

import 'purchase_service.dart';

/// Used in tests, where no store exists: nothing is for sale.
@LazySingleton(as: PurchaseService, env: [Environment.test])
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
