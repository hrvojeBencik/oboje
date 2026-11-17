import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart'
    show CategoryKind, ListType;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/events/app_event_bus.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/router/root_navigator.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/data/purchase_to_expense_bridge.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/events/item_purchased.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  // See `quick_add_item_sheet_test.dart` for why the tree is disposed
  // explicitly (drift's own cleanup `Timer` on stream cancellation).
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets(
    'ItemPurchased with a cost shows the purchase SnackBar; its action '
    'opens AddTransactionSheet prefilled with the amount, and Save links '
    'the transaction back onto the item',
    (tester) async {
      // The Add-transaction sheet this test opens is taller than
      // flutter_test's default 800x600 surface, which would leave "Home"
      // and "Save" off-screen — see `add_transaction_sheet_test.dart`.
      final Size originalSize = tester.view.physicalSize;
      final double originalRatio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(393 * 3, 1400 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.physicalSize = originalSize;
        tester.view.devicePixelRatio = originalRatio;
        tester.view.reset();
      });

      late String itemId;
      await tester.runAsync(() async {
        await getIt<FinanceRepository>().addCategory(
          name: 'Home',
          icon: '🏠',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
        final ShoppingList list = await getIt<ListsRepository>().createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        final ListItem item = await getIt<ListsRepository>().addItem(
          list.id,
          'Tiles for shower wall',
        );
        itemId = item.id;
      });

      // A minimal `MaterialApp` keyed by the real `RootNavigator` is
      // enough for the bridge to find a `BuildContext` — booting the
      // whole `TwogetherApp` (router, `SessionCubit`, `SyncEngine`, the
      // pairing/auth fakes) isn't needed to exercise the bridge itself
      // and only adds fragile, unrelated moving parts.
      final RootNavigator rootNavigator = getIt<RootNavigator>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorKey: rootNavigator.navigatorKey,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );

      final PurchaseToExpenseBridge bridge = getIt<PurchaseToExpenseBridge>();
      bridge.start();

      // Emitted directly (this is exactly what
      // `ListsRepository.markPurchased` does internally once an item
      // with a cost is marked purchased — see its own tests for that
      // half of the contract) so the bridge's reaction — a SnackBar,
      // which starts a real `AnimationController` — runs in the test's
      // normal zone rather than inside a `tester.runAsync` callback:
      // `WidgetTester.runAsync`'s own doc warns that a widget test can
      // hang forever on a Future/animation a `runAsync` callback started
      // ("Fake async environment is unable to resolve a future that was
      // created in runAsync").
      getIt<AppEventBus>().emit(
        ItemPurchased(
          itemId: itemId,
          listId: 'l1',
          listName: 'Bathroom renovation',
          text: 'Tiles for shower wall',
          estimatedCost: 3200,
        ),
      );
      // A bounded `pump` (not `pumpAndSettle`, which would wait out the
      // SnackBar's whole `duration`) that also lets its entrance slide-in
      // transition finish, so the tap below lands on its final resting
      // position instead of mid-animation.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Added to your purchases'), findsOneWidget);
      expect(find.text('Add expense'), findsOneWidget);

      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();
      // The snackbar action and the sheet's save button share a label.
      final Finder saveButton = find.descendant(
        of: find.byType(AddTransactionSheet),
        matching: find.widgetWithText(AppButton, 'Add expense'),
      );

      // Prefilled amount and note, from the purchased item.
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is AppAmountText && w.text == '€32,00',
        ),
        findsOneWidget,
      );
      expect(find.text('Tiles for shower wall'), findsOneWidget);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      ListItem? updatedItem;
      List<Transaction> transactions = const <Transaction>[];
      await tester.runAsync(() async {
        updatedItem = await getIt<ListsRepository>().watchItem(itemId).first;
        transactions = await getIt<FinanceRepository>()
            .watchTransactions()
            .first;
      });

      expect(updatedItem?.linkedTransactionId, isNotNull);
      final Transaction transaction = transactions.singleWhere(
        (Transaction t) => t.sourceItemId == itemId,
      );
      expect(transaction.amount, 3200);
      expect(transaction.id, updatedItem?.linkedTransactionId);

      await disposeTree(tester);
    },
  );

  testWidgets('ItemPurchased while a modal bottom sheet is open is queued: no '
      'SnackBar shows until the sheet closes, then it shows with a working '
      'Add expense action', (tester) async {
    // Same oversized surface as the test above, since this one also
    // opens `AddTransactionSheet`.
    final Size originalSize = tester.view.physicalSize;
    final double originalRatio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(393 * 3, 1400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalRatio;
      tester.view.reset();
    });

    late String itemId;
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().addCategory(
        name: 'Home',
        icon: '🏠',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      final ShoppingList list = await getIt<ListsRepository>().createList(
        name: 'Bathroom renovation',
        type: ListType.complex,
      );
      final ListItem item = await getIt<ListsRepository>().addItem(
        list.id,
        'Lamp',
      );
      itemId = item.id;
    });

    // `navigatorObservers` here is what `TwogetherApp` wires up for real
    // via `AppRouter.config(navigatorObservers: () =>
    // [rootNavigator.observer])`; registering the same instance
    // directly on this bare `MaterialApp`'s own (only) `Navigator` is
    // enough to exercise it without booting the whole app/router.
    final RootNavigator rootNavigator = getIt<RootNavigator>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorKey: rootNavigator.navigatorKey,
        navigatorObservers: [rootNavigator.observer],
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => const SizedBox(height: 200),
              ),
              child: const Text('Open sheet'),
            ),
          ),
        ),
      ),
    );

    // Stand-in for the item detail sheet still being open at the moment
    // `ItemPurchased` fires — any modal bottom sheet route exercises
    // `PopupRouteObserver` the same way.
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    expect(rootNavigator.observer.popupOnTop, isTrue);

    final PurchaseToExpenseBridge bridge = getIt<PurchaseToExpenseBridge>();
    bridge.start();

    getIt<AppEventBus>().emit(
      ItemPurchased(
        itemId: itemId,
        listId: 'l1',
        listName: 'Bathroom renovation',
        text: 'Lamp',
        estimatedCost: 1500,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('Added to your purchases'),
      findsNothing,
      reason:
          'a SnackBar shown while the sheet is open would render '
          'underneath it and auto-dismiss before the sheet closes, so it '
          'must not show yet',
    );

    // Close the sheet (swipe-down or barrier tap on device; popping the
    // route directly is the same signal `PopupRouteObserver` reacts to).
    Navigator.of(tester.element(find.byType(SizedBox))).pop();
    await tester.pumpAndSettle();

    expect(rootNavigator.observer.popupOnTop, isFalse);
    expect(
      find.text('Added to your purchases'),
      findsOneWidget,
      reason:
          'once the sheet closes and popupsCleared fires, the queued '
          'SnackBar must show',
    );
    expect(find.text('Add expense'), findsOneWidget);

    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€15,00',
      ),
      findsOneWidget,
    );
    expect(find.text('Lamp'), findsOneWidget);

    await disposeTree(tester);
  });
}
