/// A thin, plugin-free view of RevenueCat. `RevenueCatPurchaseService` talks
/// only to this, so its logic is testable with a fake and the
/// `purchases_flutter` plugin is touched in exactly one file
/// (`plugin_revenuecat_client.dart`).
abstract class RevenueCatClient {
  /// Whether RevenueCat can run on this platform (iOS and Android only).
  bool get isSupported;

  /// Configures the SDK once, anonymously. Throws when it cannot.
  Future<void> configure();

  /// Signs [appUserId] (the Supabase user id) in and returns what the store
  /// knows about them, so an existing subscription counts from launch.
  Future<RcCustomerInfo> logIn(String appUserId);

  /// Signs out; a no-op when RevenueCat is anonymous.
  Future<void> logOut();

  /// Sets the `partnership_id` subscriber attribute; `null` clears it.
  Future<void> setPartnershipId(String? partnershipId);

  /// The packages of the `default` offering.
  Future<List<RcPackage>> packages();

  /// Buys the package with [packageId] (for example `$rc_annual`). Throws
  /// [RcException].
  Future<RcCustomerInfo> purchase(String packageId);

  /// Restores purchases. Throws [RcException].
  Future<RcCustomerInfo> restore();

  /// Customer info updates (a purchase, a renewal, an expiry, a login).
  Stream<RcCustomerInfo> get customerInfo;
}

/// One package of the offering, with the store's own price string.
class RcPackage {
  const RcPackage({
    required this.packageId,
    required this.priceString,
    this.trialEligible = false,
  });

  /// `$rc_monthly`, `$rc_annual`, ...
  final String packageId;

  /// Localized, for example "€29.99".
  final String priceString;

  /// This buyer would get a free trial with it.
  final bool trialEligible;
}

/// The buyer's `plus` entitlement.
class RcCustomerInfo {
  const RcCustomerInfo({required this.plusActive, this.plusExpiresAt});

  final bool plusActive;

  /// When it ends; null with [plusActive] means it never does.
  final DateTime? plusExpiresAt;
}

/// Why a store call failed, reduced to what the app reacts to.
enum RcErrorKind {
  cancelled,
  network,
  notAllowed,
  alreadyOwned,
  pending,
  other,
}

class RcException implements Exception {
  const RcException(this.kind);

  final RcErrorKind kind;

  @override
  String toString() => 'RcException(${kind.name})';
}
