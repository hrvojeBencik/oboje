import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../session/current_partnership.dart';
import '../util/clock.dart';
import 'plus_feature.dart';
import 'plus_status.dart';
import 'store_entitlement.dart';

/// How many savings goals the free tier allows.
const int kFreeGoalLimit = 1;

/// Whether the Plus gates are enforced. On by default everywhere, including
/// store builds from tool/build_store.sh. A tester build can turn them off
/// with `--dart-define=PLUS_ENFORCED=false` (`PLUS_ENFORCED=false
/// tool/build_store.sh ...`) so every feature is free; never ship one.
const bool kPlusEnforced = bool.fromEnvironment(
  'PLUS_ENFORCED',
  defaultValue: true,
);

/// The single place that decides what Oboje Plus unlocks. Every gated
/// entry point asks one of the `can...` members here (the UI turns a
/// `false` into the paywall, see `requirePlus`); nothing else looks at the
/// entitlement.
///
/// The status comes from the active partnership (`CurrentPartnership
/// .plusUntil`, mirrored from the server), so both partners share it.
/// The store's own view of the buyer (`StoreEntitlement`) is a second
/// input: it unlocks the buyer's phone right after a purchase or restore,
/// until `plus_until` arrives through sync. The later of the two wins.
/// Debug builds can also grant Plus locally with [debugGrant].
@lazySingleton
class PlusAccess {
  PlusAccess(this._partnership, this._clock, this._store) {
    _partnership.plusUntilListenable.addListener(_refresh);
    _store.listenable.addListener(_refresh);
    _status = ValueNotifier<PlusStatus>(_compute());
  }

  final CurrentPartnership _partnership;
  final Clock _clock;
  final StoreEntitlement _store;
  late final ValueNotifier<PlusStatus> _status;
  bool _debugGrant = false;

  PlusStatus _compute() {
    final DateTime now = _clock.now();
    if (kDebugMode && _debugGrant) {
      return PlusStatus.active(now.add(const Duration(days: 30)));
    }
    DateTime? until = _partnership.plusUntil;
    final DateTime? fromStore = _store.until;
    if (fromStore != null && (until == null || fromStore.isAfter(until))) {
      until = fromStore;
    }
    return PlusStatus.fromPlusUntil(until, now);
  }

  void _refresh() {
    final PlusStatus next = _compute();
    // A debug grant's end moves with the clock; do not notify for that.
    if (next.isActive != _status.value.isActive ||
        (!_debugGrant && next != _status.value)) {
      _status.value = next;
    }
  }

  /// The current status, re-evaluated against the clock so a lapsed
  /// entitlement is never reported as active.
  PlusStatus get status {
    _refresh();
    return _status.value;
  }

  bool get isPlus => status.isActive;

  /// Whether a gated feature is usable: Plus, or gates not enforced in this
  /// build (see [kPlusEnforced]).
  bool get _unlocked => !kPlusEnforced || isPlus;

  /// Notifies when the status changes; for widgets.
  ValueListenable<PlusStatus> get listenable => _status;

  /// The status now, then every change.
  Stream<PlusStatus> watch() {
    late StreamController<PlusStatus> controller;
    void onChange() => controller.add(_status.value);
    controller = StreamController<PlusStatus>(
      onListen: () {
        controller.add(status);
        _status.addListener(onChange);
      },
      onCancel: () => _status.removeListener(onChange),
    );
    return controller.stream;
  }

  /// Debug builds only: pretend the partnership has Plus, so the gates can
  /// be tried before a store exists. Ignored in release builds.
  bool get debugGrant => _debugGrant;
  set debugGrant(bool value) {
    if (!kDebugMode) return;
    _debugGrant = value;
    _refresh();
  }

  // One member per gate. Free tier: everything except the below.

  /// Adding photos to items and receipts to expenses. Existing ones stay
  /// viewable either way.
  bool get canAddPhotos => _unlocked;

  /// Setting or editing a list budget. Existing budgets stay visible.
  bool get canUseBudgets => _unlocked;

  /// The monthly spending overview screen.
  bool get canSeeOverview => _unlocked;

  /// A savings goal: the free tier allows [kFreeGoalLimit], where
  /// [existingGoals] is how many already exist.
  bool canCreateGoal(int existingGoals) =>
      _unlocked || existingGoals < kFreeGoalLimit;

  /// Home-screen widgets showing data.
  bool get canUseWidgets => _unlocked;

  /// Showing the phone's calendars next to Oboje's.
  bool get canUsePhoneCalendars => _unlocked;

  /// Alternative app icons (not built yet).
  bool get canChangeAppIcon => _unlocked;

  /// Scanning a receipt or a paper list from a photo.
  bool get canScan => _unlocked;

  /// The receipt archive and warranty reminders.
  bool get canUseReceipts => _unlocked;

  /// The gate for [feature]. Goals need a count, so they pass
  /// [existingGoals].
  bool allows(PlusFeature feature, {int existingGoals = 0}) =>
      switch (feature) {
        PlusFeature.photos => canAddPhotos,
        PlusFeature.budgets => canUseBudgets,
        PlusFeature.overview => canSeeOverview,
        PlusFeature.goals => canCreateGoal(existingGoals),
        PlusFeature.widgets => canUseWidgets,
        PlusFeature.phoneCalendars => canUsePhoneCalendars,
        PlusFeature.appIcons => canChangeAppIcon,
        PlusFeature.scan => canScan,
        PlusFeature.receipts => canUseReceipts,
      };
}
