import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../features/auth/domain/entities/auth_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../session/current_partnership.dart';
import '../util/clock.dart';
import 'plus_sync_api.dart';
import 'purchase_service.dart';
import 'revenuecat_client.dart';
import 'revenuecat_config.dart';
import 'store_entitlement.dart';

/// Oboje Plus through RevenueCat.
///
/// * [start] (called once from `main`) configures the SDK, then follows the
///   session: signing in calls `logIn(<supabase user id>)`, signing out or
///   deleting the account (both end the session) calls `logOut`. The
///   `partnership_id` subscriber attribute follows
///   `CurrentPartnership.partnershipId`, so the server webhook knows which
///   partnership a purchase unlocks.
/// * Every store call is queued behind the pending login/attribute writes,
///   so a purchase never races them.
/// * The buyer's own entitlement goes to [StoreEntitlement] (from purchase,
///   restore and the SDK's customer-info updates), which `PlusAccess` reads:
///   the phone unlocks immediately. The partner gets Plus through the
///   partnership's `plus_until`, written by the webhook on store events and
///   by [PlusSyncApi] whenever this phone joins a partnership (every launch
///   too) or restores, which the store never reports.
@LazySingleton(as: PurchaseService, env: [Environment.prod])
class RevenueCatPurchaseService implements PurchaseService {
  RevenueCatPurchaseService(
    this._client,
    this._entitlement,
    this._partnership,
    this._auth,
    this._clock,
    this._plusSync,
  );

  final RevenueCatClient _client;
  final StoreEntitlement _entitlement;
  final CurrentPartnership _partnership;
  final AuthRepository _auth;
  final Clock _clock;
  final PlusSyncApi _plusSync;

  /// Paywall plan to RevenueCat package.
  static const Map<String, String> _packageOf = <String, String>{
    PlusProducts.yearly: RevenueCatConfig.annualPackage,
    PlusProducts.monthly: RevenueCatConfig.monthlyPackage,
  };

  bool _started = false;
  bool _enabled = false;
  Future<void> _queue = Future<void>.value();
  String? _loggedInId;
  String? _sentPartnershipId;
  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<RcCustomerInfo>? _infoSub;

  /// Configures RevenueCat and starts following the session. Idempotent.
  /// Does nothing on platforms without a store.
  void start() {
    if (_started) return;
    _started = true;
    if (!_client.isSupported) return;
    _enabled = true;
    _enqueue(() async {
      try {
        await _client.configure();
      } on Object catch (error) {
        _enabled = false;
        debugPrint('RevenueCat configure failed: ${_describe(error)}');
        return;
      }
      _infoSub = _client.customerInfo.listen(_onInfo);
    });
    _authSub = _auth.authState.listen(_onAuth);
    _partnership.partnershipIdListenable.addListener(_onPartnership);
  }

  /// Stops following the session (tests).
  @visibleForTesting
  Future<void> stop() async {
    _partnership.partnershipIdListenable.removeListener(_onPartnership);
    await _authSub?.cancel();
    await _infoSub?.cancel();
  }

  @override
  bool get isAvailable => _enabled;

  // -- session ------------------------------------------------------------

  void _onAuth(AuthUser? user) {
    _enqueue(() async {
      if (!_enabled) return;
      if (user == null) {
        if (_loggedInId == null) return;
        _loggedInId = null;
        _sentPartnershipId = null;
        _entitlement.until = null;
        await _client.logOut();
        return;
      }
      if (_loggedInId == user.id) return;
      _loggedInId = user.id;
      _sentPartnershipId = null;
      // The SDK replays its cached info when the listener is set, which is
      // before this login has run, so [_onInfo] drops it; and logging in as
      // the user the SDK already knows sends no update. Without applying
      // the login's own info, a subscription (bought or restored earlier)
      // was missing after every restart until the server's plus_until
      // arrived, if it ever did.
      _apply(await _client.logIn(user.id));
      await _syncPartnership();
    });
  }

  void _onPartnership() => _enqueue(_syncPartnership);

  Future<void> _syncPartnership() async {
    if (!_enabled || _loggedInId == null) return;
    // A guest space exists only on this device: its id is never sent. (A
    // sign-in can reach this before the session has left the guest space.)
    final String? id = _partnership.isGuest ? null : _partnership.partnershipId;
    if (id == _sentPartnershipId) return;
    _sentPartnershipId = id;
    await _client.setPartnershipId(id);
    if (id != null) unawaited(_plusSync.sync());
  }

  void _onInfo(RcCustomerInfo info) {
    if (_loggedInId == null) return;
    _apply(info);
  }

  void _apply(RcCustomerInfo info) {
    _entitlement.until = !info.plusActive
        ? null
        : info.plusExpiresAt ?? _clock.now().add(const Duration(days: 36500));
  }

  /// Runs [action] after everything queued before it; errors are logged and
  /// never break the queue.
  void _enqueue(Future<void> Function() action) {
    _queue = _queue.then((_) => action()).catchError((Object error) {
      debugPrint('RevenueCat call failed: ${_describe(error)}');
    });
  }

  /// The error's type only: store errors can carry account details.
  String _describe(Object error) =>
      error is RcException ? error.kind.name : error.runtimeType.toString();

  // -- PurchaseService ----------------------------------------------------

  @override
  Future<List<PlusOffering>> offerings() async {
    if (!_enabled) return const <PlusOffering>[];
    await _queue;
    if (!_enabled) return const <PlusOffering>[];
    final List<RcPackage> packages = await _client.packages();
    final List<PlusOffering> result = <PlusOffering>[];
    for (final MapEntry<String, String> plan in _packageOf.entries) {
      for (final RcPackage p in packages) {
        if (p.packageId == plan.value) {
          result.add(
            PlusOffering(
              productId: plan.key,
              price: p.priceString,
              trialEligible: p.trialEligible,
            ),
          );
        }
      }
    }
    return result;
  }

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    final String? packageId = _packageOf[productId];
    if (!_enabled || packageId == null) return PurchaseOutcome.unavailable;
    await _queue;
    if (_loggedInId == null) return PurchaseOutcome.unavailable;
    try {
      _apply(await _client.purchase(packageId));
      return PurchaseOutcome.success;
    } on RcException catch (e) {
      return switch (e.kind) {
        RcErrorKind.cancelled => PurchaseOutcome.cancelled,
        RcErrorKind.network => PurchaseOutcome.network,
        RcErrorKind.notAllowed => PurchaseOutcome.notAllowed,
        RcErrorKind.pending => PurchaseOutcome.pending,
        // Already subscribed on this store account: bring it back.
        RcErrorKind.alreadyOwned => await restore(),
        RcErrorKind.other => PurchaseOutcome.failed,
      };
    }
  }

  @override
  Future<PurchaseOutcome> restore() async {
    if (!_enabled) return PurchaseOutcome.unavailable;
    await _queue;
    if (_loggedInId == null) return PurchaseOutcome.unavailable;
    try {
      final RcCustomerInfo info = await _client.restore();
      _apply(info);
      if (info.plusActive) unawaited(_plusSync.sync());
      return info.plusActive
          ? PurchaseOutcome.success
          : PurchaseOutcome.nothingToRestore;
    } on RcException catch (e) {
      return switch (e.kind) {
        RcErrorKind.cancelled => PurchaseOutcome.cancelled,
        RcErrorKind.network => PurchaseOutcome.network,
        RcErrorKind.notAllowed => PurchaseOutcome.notAllowed,
        RcErrorKind.pending => PurchaseOutcome.pending,
        RcErrorKind.alreadyOwned || RcErrorKind.other => PurchaseOutcome.failed,
      };
    }
  }
}
