import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/events/app_event_bus.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/root_navigator.dart';
import '../../lists/domain/events/item_purchased.dart';
import '../../lists/domain/repositories/lists_repository.dart';
import '../domain/entities/transaction.dart';
import '../presentation/bloc/add_transaction_prefill.dart';
import '../presentation/widgets/add_transaction_sheet.dart';

/// Bridges a purchased list item into the Add-transaction sheet (spec
/// §5.2): on `ItemPurchased` (../../lists/domain/events/item_purchased.dart)
/// it shows a SnackBar from the root `ScaffoldMessenger`
/// (`RootNavigator.overlayContext`, so it works regardless of which
/// screen is on top — including none, right after the app opens)
/// offering "Add expense", which opens `showAddTransactionSheet` prefilled
/// with the item's cost, text and id; once the sheet resolves with a
/// saved transaction, it's linked back onto the item via
/// `ListsRepository.linkTransaction`. `SessionCubit` calls [start] once;
/// harmless with no active partnership, since nothing can emit
/// `ItemPurchased` until one exists.
///
/// The event most commonly arrives while the user is still looking at the
/// item detail sheet they just marked purchased from (a modal bottom
/// sheet). Showing the SnackBar immediately in that case renders it
/// underneath that sheet's route, where `RootNavigator.overlayContext`'s
/// `ScaffoldMessenger.of` still finds it and starts its dismiss timer, so
/// it's already gone by the time the sheet closes — see
/// `RootNavigator.observer`'s doc. So the event is queued instead while
/// `RootNavigator.observer.popupOnTop` is true, and shown once
/// `popupsCleared` fires (or immediately, same as before, when nothing is
/// open).
@lazySingleton
class PurchaseToExpenseBridge {
  PurchaseToExpenseBridge(
    this._bus,
    this._rootNavigator,
    this._listsRepository,
  );

  final AppEventBus _bus;
  final RootNavigator _rootNavigator;
  final ListsRepository _listsRepository;

  StreamSubscription<ItemPurchased>? _subscription;
  StreamSubscription<void>? _popupsClearedSubscription;
  final List<ItemPurchased> _pending = <ItemPurchased>[];

  /// Subscribes to `ItemPurchased` on [AppEventBus]. Safe to call again;
  /// the previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _bus.on<ItemPurchased>().listen(_onItemPurchased);
  }

  void _onItemPurchased(ItemPurchased event) {
    if (_rootNavigator.observer.popupOnTop) {
      _pending.add(event);
      // Only ever one active listener: once it fires it flushes and
      // cancels itself (see `_flushPending`), so a second purchase queued
      // before that happens must not attach a second subscription.
      _popupsClearedSubscription ??= _rootNavigator.observer.popupsCleared
          .listen((_) => _flushPending());
      return;
    }
    _showSnack(event);
  }

  void _flushPending() {
    unawaited(_popupsClearedSubscription?.cancel());
    _popupsClearedSubscription = null;
    final List<ItemPurchased> events = List<ItemPurchased>.of(_pending);
    _pending.clear();
    // `popupsCleared` fires from `PopupRouteObserver.didPop`, which runs
    // synchronously in the middle of `Navigator`'s own pop bookkeeping —
    // calling `ScaffoldMessenger.showSnackBar` (itself a `setState`) right
    // there is a re-entrant call into the framework mid-transaction and is
    // silently dropped instead of showing anything. Deferring to the next
    // post-frame callback runs it once that transaction (and the pop's
    // frame) has fully settled, same as the framework's own recommended
    // pattern for reacting to navigation changes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final ItemPurchased event in events) {
        _showSnack(event);
      }
    });
  }

  void _showSnack(ItemPurchased event) {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.purchasedSnack),
        duration: const Duration(seconds: 6),
        // See `list_detail_screen.dart`'s (M2) history for why an action
        // needs `persist: false` to actually auto-dismiss: `SnackBar`
        // defaults `persist` to `action != null`, which stops
        // `ScaffoldMessengerState`'s own dismiss `Timer` from doing
        // anything once it fires.
        persist: false,
        action: SnackBarAction(
          label: l10n.addExpense,
          onPressed: () => unawaited(_openSheet(context, event)),
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context, ItemPurchased event) async {
    final Transaction? transaction = await showAddTransactionSheet(
      context,
      prefill: AddTransactionPrefill(
        amountMinor: event.estimatedCost,
        note: event.text,
        sourceItemId: event.itemId,
      ),
    );
    if (transaction != null) {
      await _listsRepository.linkTransaction(event.itemId, transaction.id);
    }
  }

  /// Cancels the subscription. `SessionCubit` calls this from its own
  /// `close()`, mirroring every other stream it owns.
  Future<void> close() async {
    await _subscription?.cancel();
    await _popupsClearedSubscription?.cancel();
  }
}
