/// Store product ids for Oboje Plus.
abstract final class PlusProducts {
  static const String monthly = 'oboje_plus_monthly';
  static const String yearly = 'oboje_plus_yearly';
  static const List<String> all = <String>[yearly, monthly];
}

/// One purchasable plan, with the store's localized price (for example
/// "€29.99") exactly as the store formats it. [trialEligible] is true only
/// when this buyer would really get a free trial (the paywall button says
/// "Start 7-day free trial" then, "Subscribe" otherwise).
class PlusOffering {
  const PlusOffering({
    required this.productId,
    required this.price,
    this.trialEligible = false,
  });

  /// One of [PlusProducts] (the plan), not necessarily the store's id.
  final String productId;
  final String price;
  final bool trialEligible;
}

/// How a purchase or restore ended.
enum PurchaseOutcome {
  /// Plus was granted (or restored).
  success,

  /// The person backed out.
  cancelled,

  /// Restore found nothing for this account.
  nothingToRestore,

  /// No store is connected in this build yet.
  unavailable,

  /// No connection to the store.
  network,

  /// This device or account may not make purchases.
  notAllowed,

  /// The purchase waits for approval (for example Ask to Buy).
  pending,

  /// The store reported an error.
  failed,
}

/// The seam to the store (RevenueCat). The entitlement itself still
/// arrives through the partnership row, never from this service.
abstract class PurchaseService {
  /// Whether purchasing works in this build.
  bool get isAvailable;

  /// The plans on sale with store prices; empty when [isAvailable] is false.
  Future<List<PlusOffering>> offerings();

  Future<PurchaseOutcome> purchase(String productId);

  Future<PurchaseOutcome> restore();
}
