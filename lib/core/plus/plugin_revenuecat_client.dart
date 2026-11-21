import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:injectable/injectable.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'revenuecat_client.dart';
import 'revenuecat_config.dart';

/// Maps a RevenueCat error code to what the app reacts to.
@visibleForTesting
RcErrorKind kindForErrorCode(PurchasesErrorCode code) => switch (code) {
  PurchasesErrorCode.purchaseCancelledError => RcErrorKind.cancelled,
  PurchasesErrorCode.networkError ||
  PurchasesErrorCode.offlineConnectionError => RcErrorKind.network,
  PurchasesErrorCode.purchaseNotAllowedError => RcErrorKind.notAllowed,
  PurchasesErrorCode.productAlreadyPurchasedError => RcErrorKind.alreadyOwned,
  PurchasesErrorCode.paymentPendingError => RcErrorKind.pending,
  _ => RcErrorKind.other,
};

/// The only file that calls the `purchases_flutter` plugin. Not exercised by
/// unit tests (they use a fake [RevenueCatClient]).
@LazySingleton(as: RevenueCatClient, env: [Environment.prod])
class PluginRevenueCatClient implements RevenueCatClient {
  final Map<String, Package> _packages = <String, Package>{};

  @override
  bool get isSupported => !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  @override
  Future<void> configure() async {
    await Purchases.configure(
      PurchasesConfiguration(RevenueCatConfig.keyFor(ios: Platform.isIOS)),
    );
  }

  @override
  Future<RcCustomerInfo> logIn(String appUserId) async {
    final LogInResult result = await _guard(() => Purchases.logIn(appUserId));
    return _map(result.customerInfo);
  }

  @override
  Future<void> logOut() async {
    try {
      await Purchases.logOut();
    } on PlatformException catch (e) {
      // Already anonymous: nothing to do.
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.logOutWithAnonymousUserError) {
        return;
      }
      rethrow;
    }
  }

  @override
  Future<void> setPartnershipId(String? partnershipId) =>
      // The plugin takes no nulls; an empty value removes the attribute and
      // the webhook treats it as missing.
      Purchases.setAttributes(<String, String>{
        RevenueCatConfig.partnershipAttribute: partnershipId ?? '',
      });

  @override
  Future<List<RcPackage>> packages() async {
    final Offerings offerings = await _guard(Purchases.getOfferings);
    final Offering? offering =
        offerings.all[RevenueCatConfig.offeringId] ?? offerings.current;
    if (offering == null) return const <RcPackage>[];
    _packages
      ..clear()
      ..addEntries(
        offering.availablePackages.map(
          (Package p) => MapEntry<String, Package>(p.identifier, p),
        ),
      );

    // iOS tells whether the buyer may still use the trial; Android only
    // offers the trial to those who can have it.
    Map<String, IntroEligibility> eligibility = <String, IntroEligibility>{};
    if (Platform.isIOS) {
      try {
        eligibility = await Purchases.checkTrialOrIntroductoryPriceEligibility(
          offering.availablePackages
              .map((Package p) => p.storeProduct.identifier)
              .toList(),
        );
      } on Object {
        // Unknown eligibility: no trial claim.
      }
    }
    return <RcPackage>[
      for (final Package p in offering.availablePackages)
        RcPackage(
          packageId: p.identifier,
          priceString: p.storeProduct.priceString,
          trialEligible:
              _hasFreeTrial(p.storeProduct) &&
              (!Platform.isIOS ||
                  eligibility[p.storeProduct.identifier]?.status ==
                      IntroEligibilityStatus.introEligibilityStatusEligible),
        ),
    ];
  }

  bool _hasFreeTrial(StoreProduct product) =>
      product.defaultOption?.freePhase != null ||
      (product.introductoryPrice?.price == 0);

  @override
  Future<RcCustomerInfo> purchase(String packageId) async {
    final Package? package = _packages[packageId];
    if (package == null) throw const RcException(RcErrorKind.other);
    final PurchaseResult result = await _guard(
      () => Purchases.purchase(PurchaseParams.package(package)),
    );
    return _map(result.customerInfo);
  }

  @override
  Future<RcCustomerInfo> restore() async =>
      _map(await _guard(Purchases.restorePurchases));

  @override
  Stream<RcCustomerInfo> get customerInfo {
    late StreamController<RcCustomerInfo> controller;
    void listener(CustomerInfo info) => controller.add(_map(info));
    controller = StreamController<RcCustomerInfo>.broadcast(
      onListen: () => Purchases.addCustomerInfoUpdateListener(listener),
      onCancel: () => Purchases.removeCustomerInfoUpdateListener(listener),
    );
    return controller.stream;
  }

  RcCustomerInfo _map(CustomerInfo info) {
    final EntitlementInfo? plus =
        info.entitlements.active[RevenueCatConfig.entitlementId];
    if (plus == null) return const RcCustomerInfo(plusActive: false);
    final String? expires = plus.expirationDate;
    return RcCustomerInfo(
      plusActive: true,
      plusExpiresAt: expires == null ? null : DateTime.tryParse(expires),
    );
  }

  /// Turns plugin errors into [RcException]s, keeping no message text.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      throw RcException(kindForErrorCode(PurchasesErrorHelper.getErrorCode(e)));
    }
  }
}
