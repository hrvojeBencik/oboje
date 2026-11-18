/// RevenueCat configuration for Oboje Plus.
///
/// The SDK keys are public by design (they ship in every app binary and can
/// only read offerings and make purchases for the signed-in user), so they
/// live in source. Secrets (the webhook secret, store keys) never do.
abstract final class RevenueCatConfig {
  /// Public SDK key of the RevenueCat app for iOS.
  static const String iosKey = 'appl_ozexqpKORLhLpvwHvrZcVIzatVV';

  /// Public SDK key of the RevenueCat app for Android.
  static const String androidKey = 'goog_kaxkuoIXiSkjwWkCTyfnQHstaDw';

  /// Public SDK key of the RevenueCat Test Store, which simulates
  /// purchases without the App Store or Google Play.
  static const String testKey = 'test_FGiepaxdFdCSiOtHZqasXuCVglV';

  /// Selects the Test Store key instead of the platform key. Defaults to
  /// true until the App Store / Play products are live; then build with
  /// `--dart-define=RC_TEST_STORE=false` (see store/README.md).
  static const bool useTestStore = bool.fromEnvironment(
    'RC_TEST_STORE',
    defaultValue: true,
  );

  /// The entitlement lookup key that unlocks Oboje Plus.
  static const String entitlementId = 'plus';

  /// The offering the paywall reads.
  static const String offeringId = 'default';

  /// Package identifiers inside the offering.
  static const String monthlyPackage = r'$rc_monthly';
  static const String annualPackage = r'$rc_annual';

  /// Subscriber attribute that tells the webhook which partnership to
  /// unlock (see supabase/functions/revenuecat-webhook).
  static const String partnershipAttribute = 'partnership_id';

  /// The key for this build: the Test Store key when [useTestStore], else
  /// the platform key. [ios] says which platform key applies.
  static String keyFor({required bool ios}) =>
      useTestStore ? testKey : (ios ? iosKey : androidKey);
}
