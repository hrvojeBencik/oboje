import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart'
    show PurchasesErrorCode;
import 'package:oboje_app/core/plus/plugin_revenuecat_client.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/plus_sync_api.dart';
import 'package:oboje_app/core/plus/purchase_service.dart';
import 'package:oboje_app/core/plus/revenuecat_client.dart';
import 'package:oboje_app/core/plus/revenuecat_purchase_service.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';

class _FakeClient implements RevenueCatClient {
  final List<String> calls = <String>[];
  final StreamController<RcCustomerInfo> infos =
      StreamController<RcCustomerInfo>.broadcast();
  bool supported = true;
  bool failConfigure = false;
  List<RcPackage> offered = const <RcPackage>[
    RcPackage(
      packageId: r'$rc_annual',
      priceString: '€27.49',
      trialEligible: true,
    ),
    RcPackage(packageId: r'$rc_monthly', priceString: '€3.49'),
    RcPackage(packageId: r'$rc_lifetime', priceString: '€99.00'),
  ];
  RcCustomerInfo purchaseInfo = RcCustomerInfo(
    plusActive: true,
    plusExpiresAt: DateTime.utc(2026, 11, 25),
  );
  RcCustomerInfo restoreInfo = const RcCustomerInfo(plusActive: false);
  RcCustomerInfo loginInfo = const RcCustomerInfo(plusActive: false);
  RcException? purchaseError;
  List<RcException> restoreErrors = <RcException>[];

  @override
  bool get isSupported => supported;

  @override
  Future<void> configure() async {
    calls.add('configure');
    if (failConfigure) throw StateError('no');
  }

  @override
  Future<RcCustomerInfo> logIn(String appUserId) async {
    calls.add('logIn:$appUserId');
    return loginInfo;
  }

  @override
  Future<void> logOut() async => calls.add('logOut');

  @override
  Future<void> setPartnershipId(String? id) async =>
      calls.add('partnership:$id');

  @override
  Future<List<RcPackage>> packages() async => offered;

  @override
  Future<RcCustomerInfo> purchase(String packageId) async {
    calls.add('purchase:$packageId');
    final RcException? e = purchaseError;
    if (e != null) throw e;
    return purchaseInfo;
  }

  @override
  Future<RcCustomerInfo> restore() async {
    calls.add('restore');
    if (restoreErrors.isNotEmpty) throw restoreErrors.removeAt(0);
    return restoreInfo;
  }

  @override
  Stream<RcCustomerInfo> get customerInfo => infos.stream;
}

class _FakePlusSync implements PlusSyncApi {
  int calls = 0;

  @override
  Future<void> sync() async => calls++;
}

class _MutableClock implements Clock {
  _MutableClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

void main() {
  final DateTime now = DateTime.utc(2026, 11, 18, 12);
  const AuthUser ana = AuthUser(id: 'ana-id', email: 'a@b.test');

  late _FakeClient client;
  late StoreEntitlement entitlement;
  late CurrentPartnership partnership;
  late FakeAuthRepository auth;
  late PlusAccess access;
  late _FakePlusSync plusSync;
  late RevenueCatPurchaseService service;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    client = _FakeClient();
    entitlement = StoreEntitlement();
    partnership = CurrentPartnership();
    auth = FakeAuthRepository();
    final _MutableClock clock = _MutableClock(now);
    access = PlusAccess(partnership, clock, entitlement);
    plusSync = _FakePlusSync();
    service = RevenueCatPurchaseService(
      client,
      entitlement,
      partnership,
      auth,
      clock,
      plusSync,
    );
  });

  tearDown(() async {
    await service.stop();
    await client.infos.close();
  });

  Future<void> signInAndStart() async {
    auth.setUser(ana);
    service.start();
    await settle();
    await settle();
  }

  group('startup and session', () {
    test('configures once, then logs the supabase user in', () async {
      await signInAndStart();
      service.start();
      await settle();
      expect(client.calls, <String>['configure', 'logIn:ana-id']);
      expect(service.isAvailable, isTrue);
    });

    test(
      'logs out when the session ends (sign-out, account deletion)',
      () async {
        await signInAndStart();
        auth.setUser(null);
        await settle();
        expect(client.calls.last, 'logOut');
        // A second null does nothing.
        auth.setUser(null);
        await settle();
        expect(client.calls.where((String c) => c == 'logOut'), hasLength(1));
      },
    );

    test('a subscription the store already knows unlocks Plus at launch, '
        'without a purchase or restore', () async {
      client.loginInfo = RcCustomerInfo(
        plusActive: true,
        plusExpiresAt: DateTime.utc(2027, 1, 5),
      );
      await signInAndStart();
      expect(entitlement.until, DateTime.utc(2027, 1, 5));
      expect(access.isPlus, isTrue);
    });

    test('a different user logs in again', () async {
      await signInAndStart();
      auth.setUser(const AuthUser(id: 'ben-id', email: 'b@b.test'));
      await settle();
      expect(client.calls, contains('logIn:ben-id'));
    });

    test('signed out at launch never logs out', () async {
      service.start();
      await settle();
      expect(client.calls, <String>['configure']);
    });

    test('unsupported platform: unavailable, nothing is called', () async {
      client.supported = false;
      await signInAndStart();
      expect(client.calls, isEmpty);
      expect(service.isAvailable, isFalse);
      expect(await service.offerings(), isEmpty);
      expect(
        await service.purchase(PlusProducts.yearly),
        PurchaseOutcome.unavailable,
      );
    });

    test('configure failure makes it unavailable', () async {
      client.failConfigure = true;
      await signInAndStart();
      expect(service.isAvailable, isFalse);
      expect(client.calls, <String>['configure']);
    });
  });

  group('partnership attribute', () {
    void pair(String id) => partnership.set(
      partnershipId: id,
      userId: 'ana-id',
      partnerId: 'ben-id',
      currency: 'EUR',
    );

    test('is sent after login and follows every change', () async {
      await signInAndStart();
      pair('p1');
      await settle();
      pair('p1');
      pair('p2');
      await settle();
      partnership.clear();
      await settle();
      expect(
        client.calls.where((String c) => c.startsWith('partnership:')),
        <String>['partnership:p1', 'partnership:p2', 'partnership:null'],
      );
    });

    test("a guest space's id is never sent", () async {
      partnership.set(
        partnershipId: 'guest-space',
        userId: 'guest',
        partnerId: null,
        currency: 'EUR',
        isGuest: true,
      );
      await signInAndStart();
      expect(client.calls, <String>['configure', 'logIn:ana-id']);
    });

    test('an id known before login is sent right after it', () async {
      pair('p1');
      await signInAndStart();
      expect(client.calls, <String>[
        'configure',
        'logIn:ana-id',
        'partnership:p1',
      ]);
    });

    test('nothing is sent while signed out', () async {
      service.start();
      pair('p1');
      await settle();
      expect(client.calls, <String>['configure']);
    });

    // Issue #2: Plus bought in an earlier partnership, or by the partner,
    // must reach the new one. The server checks both partners' stores.
    test('every new partnership asks the server to sync Plus', () async {
      await signInAndStart();
      expect(plusSync.calls, 0);
      pair('p1');
      await settle();
      expect(plusSync.calls, 1);
      pair('p1');
      await settle();
      expect(plusSync.calls, 1);
      partnership.clear();
      await settle();
      expect(plusSync.calls, 1);
      pair('p2');
      await settle();
      expect(plusSync.calls, 2);
    });
  });

  group('offerings', () {
    test('maps annual/monthly with store prices, ignores lifetime', () async {
      await signInAndStart();
      final List<PlusOffering> offers = await service.offerings();
      expect(offers.map((PlusOffering o) => o.productId), <String>[
        PlusProducts.yearly,
        PlusProducts.monthly,
      ]);
      expect(offers[0].price, '€27.49');
      expect(offers[0].trialEligible, isTrue);
      expect(offers[1].price, '€3.49');
      expect(offers[1].trialEligible, isFalse);
    });

    test('no matching packages gives none', () async {
      client.offered = const <RcPackage>[
        RcPackage(packageId: r'$rc_lifetime', priceString: '€99'),
      ];
      await signInAndStart();
      expect(await service.offerings(), isEmpty);
    });
  });

  group('purchase', () {
    test('success unlocks Plus at once through PlusAccess', () async {
      pairAs(partnership);
      await signInAndStart();
      expect(access.isPlus, isFalse);

      final PurchaseOutcome outcome = await service.purchase(
        PlusProducts.yearly,
      );
      expect(outcome, PurchaseOutcome.success);
      expect(client.calls, contains(r'purchase:$rc_annual'));
      expect(entitlement.until, DateTime.utc(2026, 11, 25));
      expect(access.isPlus, isTrue);
      expect(access.canUseBudgets, isTrue);
    });

    test('monthly buys the monthly package', () async {
      await signInAndStart();
      await service.purchase(PlusProducts.monthly);
      expect(client.calls, contains(r'purchase:$rc_monthly'));
    });

    test('an entitlement without an end date never lapses', () async {
      client.purchaseInfo = const RcCustomerInfo(plusActive: true);
      await signInAndStart();
      await service.purchase(PlusProducts.yearly);
      expect(
        entitlement.until!.isAfter(now.add(const Duration(days: 3650))),
        isTrue,
      );
    });

    test('the purchase waits for a just-changed attribute', () async {
      await signInAndStart();
      pairAs(partnership);
      await service.purchase(PlusProducts.yearly);
      expect(client.calls, <String>[
        'configure',
        'logIn:ana-id',
        'partnership:p1',
        r'purchase:$rc_annual',
      ]);
    });

    test('cancelled is silent and does not unlock', () async {
      client.purchaseError = const RcException(RcErrorKind.cancelled);
      await signInAndStart();
      expect(
        await service.purchase(PlusProducts.yearly),
        PurchaseOutcome.cancelled,
      );
      expect(access.isPlus, isFalse);
    });

    test('errors map to outcomes', () async {
      await signInAndStart();
      final Map<RcErrorKind, PurchaseOutcome> expected =
          <RcErrorKind, PurchaseOutcome>{
            RcErrorKind.network: PurchaseOutcome.network,
            RcErrorKind.notAllowed: PurchaseOutcome.notAllowed,
            RcErrorKind.pending: PurchaseOutcome.pending,
            RcErrorKind.other: PurchaseOutcome.failed,
          };
      for (final MapEntry<RcErrorKind, PurchaseOutcome> e in expected.entries) {
        client.purchaseError = RcException(e.key);
        expect(
          await service.purchase(PlusProducts.yearly),
          e.value,
          reason: e.key.name,
        );
      }
    });

    test('already owned restores instead', () async {
      client.purchaseError = const RcException(RcErrorKind.alreadyOwned);
      client.restoreInfo = RcCustomerInfo(
        plusActive: true,
        plusExpiresAt: DateTime.utc(2026, 12, 1),
      );
      await signInAndStart();
      expect(
        await service.purchase(PlusProducts.yearly),
        PurchaseOutcome.success,
      );
      expect(client.calls, contains('restore'));
      expect(access.isPlus, isTrue);
    });

    test('unknown plan is unavailable', () async {
      await signInAndStart();
      expect(await service.purchase('nope'), PurchaseOutcome.unavailable);
    });
  });

  group('restore', () {
    test('with an active entitlement unlocks', () async {
      client.restoreInfo = RcCustomerInfo(
        plusActive: true,
        plusExpiresAt: DateTime.utc(2026, 12, 1),
      );
      await signInAndStart();
      expect(await service.restore(), PurchaseOutcome.success);
      expect(access.isPlus, isTrue);
    });

    test('a restored subscription is synced to the partnership', () async {
      client.restoreInfo = RcCustomerInfo(
        plusActive: true,
        plusExpiresAt: DateTime.utc(2026, 12, 1),
      );
      await signInAndStart();
      await service.restore();
      expect(plusSync.calls, 1);
    });

    test('with nothing found reports it', () async {
      await signInAndStart();
      expect(await service.restore(), PurchaseOutcome.nothingToRestore);
      expect(access.isPlus, isFalse);
    });

    test('network error', () async {
      client.restoreErrors = <RcException>[
        const RcException(RcErrorKind.network),
      ];
      await signInAndStart();
      expect(await service.restore(), PurchaseOutcome.network);
    });
  });

  group('customer info updates', () {
    test('a renewal or expiry moves the buyer, sign-out clears it', () async {
      await signInAndStart();
      client.infos.add(
        RcCustomerInfo(
          plusActive: true,
          plusExpiresAt: DateTime.utc(2026, 12, 18),
        ),
      );
      await settle();
      expect(access.isPlus, isTrue);

      client.infos.add(const RcCustomerInfo(plusActive: false));
      await settle();
      expect(access.isPlus, isFalse);

      client.infos.add(
        RcCustomerInfo(plusActive: true, plusExpiresAt: DateTime.utc(2027)),
      );
      await settle();
      expect(access.isPlus, isTrue);
      auth.setUser(null);
      await settle();
      expect(access.isPlus, isFalse);
    });

    test('updates are ignored while signed out', () async {
      service.start();
      await settle();
      client.infos.add(
        RcCustomerInfo(plusActive: true, plusExpiresAt: DateTime.utc(2027)),
      );
      await settle();
      expect(entitlement.until, isNull);
    });
  });

  test('error codes map to what the app reacts to', () {
    expect(
      kindForErrorCode(PurchasesErrorCode.purchaseCancelledError),
      RcErrorKind.cancelled,
    );
    expect(
      kindForErrorCode(PurchasesErrorCode.networkError),
      RcErrorKind.network,
    );
    expect(
      kindForErrorCode(PurchasesErrorCode.offlineConnectionError),
      RcErrorKind.network,
    );
    expect(
      kindForErrorCode(PurchasesErrorCode.purchaseNotAllowedError),
      RcErrorKind.notAllowed,
    );
    expect(
      kindForErrorCode(PurchasesErrorCode.productAlreadyPurchasedError),
      RcErrorKind.alreadyOwned,
    );
    expect(
      kindForErrorCode(PurchasesErrorCode.paymentPendingError),
      RcErrorKind.pending,
    );
    expect(
      kindForErrorCode(PurchasesErrorCode.storeProblemError),
      RcErrorKind.other,
    );
  });
}

void pairAs(CurrentPartnership partnership) => partnership.set(
  partnershipId: 'p1',
  userId: 'ana-id',
  partnerId: 'ben-id',
  currency: 'EUR',
);
