import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/router/app_router.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/bloc/list_detail_cubit.dart';
import 'package:twogether_app/features/lists/presentation/screens/list_detail_screen.dart';

/// A minimal two-route stack (Lists → Detail) used only by the
/// disappearing-list test below, so it can push/pop through the real
/// `context.router` without booting `AppRouter`'s splash/session/shell
/// routes.
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: ListsRoute.page, initial: true),
    AutoRoute(page: ListDetailRoute.page),
  ];
}

void main() {
  // `ListDetailCubit.undoDelay` is left at its real 6s default here (unlike
  // the cubit unit tests): the swipe-delete test below cancels it via the
  // UI well within that window, and shrinking it risks the real `Timer`
  // firing for real mid-interaction (drag + pumpAndSettle can easily take
  // longer than a few tens of milliseconds), which would commit the
  // delete for real before "Undo" is tapped.
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<ShoppingList> pumpDetail(
    WidgetTester tester, {
    ListType type = ListType.simple,
  }) async {
    late ShoppingList list;
    // Real Drift/sqlite3 FFI round trip: needs `runAsync` under the
    // fake-async zone `testWidgets` runs in, same as `lists_screen_test`.
    await tester.runAsync(
      () => getIt<ListsRepository>()
          .createList(name: 'Groceries', type: type)
          .then((ShoppingList created) => list = created),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ListDetailScreen(listId: list.id),
      ),
    );
    await tester.pumpAndSettle();
    return list;
  }

  Future<void> addItem(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  // See `lists_screen_test.dart` for why the tree is disposed explicitly
  // at the end of each test instead of relying on automatic teardown.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('shows the list name and an empty add-item field', (
    tester,
  ) async {
    await pumpDetail(tester);

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Add item'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    'add two items via the field, check one, and it moves under Done',
    (tester) async {
      await pumpDetail(tester);

      await addItem(tester, 'Olive oil');
      await addItem(tester, 'Lemons');

      expect(find.text('Olive oil'), findsOneWidget);
      expect(find.text('Lemons'), findsOneWidget);
      expect(find.text('Done'), findsNothing);

      await tester.tap(find.text('Olive oil'));
      await tester.pumpAndSettle();

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Olive oil'), findsOneWidget);
      expect(find.text('Lemons'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets('swipe-delete an item shows undo and Undo restores it', (
    tester,
  ) async {
    await pumpDetail(tester);

    await addItem(tester, 'Bread');
    expect(find.text('Bread'), findsOneWidget);

    await tester.drag(find.text('Bread'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Item deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Bread'), findsOneWidget);
    expect(
      find.text('Item deleted'),
      findsNothing,
      reason:
          'the SnackBar must disappear immediately once Undo is tapped, '
          'not linger until its own duration elapses',
    );

    await disposeTree(tester);
  });

  testWidgets(
    'swipe-delete one of several items, then Undo restores just that one',
    (tester) async {
      await pumpDetail(tester);
      await addItem(tester, 'Bread');
      await addItem(tester, 'Milk');
      await addItem(tester, 'Eggs');

      // Swipe the FIRST (top) item, not the last, so the two below it have
      // to shift up — exercises `ReorderableListView`'s bookkeeping instead
      // of only ever deleting from the tail.
      await tester.drag(find.text('Bread'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Item deleted'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Eggs'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Bread'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Eggs'), findsOneWidget);
      expect(
        find.text('Item deleted'),
        findsNothing,
        reason:
            'the SnackBar must disappear immediately once Undo is tapped, '
            'not linger until its own duration elapses',
      );

      await disposeTree(tester);
    },
  );

  testWidgets('swipe-delete then Undo restores the item in the repository too '
      '(not just the UI) once undoDelay has fully elapsed', (tester) async {
    final Duration originalDelay = ListDetailCubit.undoDelay;
    // Long enough that the drag/settle/tap sequence above can never eat
    // into it by accident, short enough to really wait out in a test.
    ListDetailCubit.undoDelay = const Duration(milliseconds: 1200);
    addTearDown(() => ListDetailCubit.undoDelay = originalDelay);

    final ShoppingList list = await pumpDetail(tester);
    await addItem(tester, 'Bread');

    late String itemId;
    await tester.runAsync(() async {
      final List<ListItem> items = await getIt<ListsRepository>()
          .watchItems(list.id)
          .first;
      itemId = items.first.id;
    });

    await tester.drag(find.text('Bread'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Item deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(find.text('Bread'), findsOneWidget);

    // Wait out the full (shortened) undoDelay for real: if `undoDelete`
    // failed to cancel the pending delete's Timer, this is where the
    // repository call would fire despite Undo having been tapped.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1500)),
    );
    await tester.pump();

    expect(find.text('Bread'), findsOneWidget);

    ListItem? persisted;
    await tester.runAsync(() async {
      persisted = await getIt<ListsRepository>().watchItem(itemId).first;
    });
    expect(persisted, isNotNull, reason: 'item was deleted from the repo');

    await disposeTree(tester);
  });

  testWidgets(
    'the undo SnackBar always disappears before ListDetailCubit.undoDelay '
    'elapses, so Undo can never be tapped after the delete already fired',
    (tester) async {
      await pumpDetail(tester);
      await addItem(tester, 'Bread');

      await tester.drag(find.text('Bread'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      final SnackBar snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(
        snackBar.duration,
        lessThan(ListDetailCubit.undoDelay),
        reason:
            'the SnackBar must hide well before the deferred delete fires, '
            'otherwise "Undo" can still be visible (and tappable) after the '
            'repository delete already ran',
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'marking a complex item with a cost as purchased shows the purchase '
    'SnackBar (from the screen, not the sheet — see showItemDetailSheet\'s '
    'onPurchasedWithCost doc) and it is gone after 5s',
    (tester) async {
      final ShoppingList list = await pumpDetail(
        tester,
        type: ListType.complex,
      );
      await addItem(tester, 'Grout');

      late String itemId;
      await tester.runAsync(() async {
        final List<ListItem> items = await getIt<ListsRepository>()
            .watchItems(list.id)
            .first;
        itemId = items.first.id;
        await getIt<ListsRepository>().updateItem(itemId, estimatedCost: 1500);
      });

      await tester.tap(find.text('Grout'));
      await tester.pumpAndSettle();

      // The sheet's content is a `SingleChildScrollView`
      // (`AppBottomSheet`); with every field populated "Mark as purchased"
      // can sit below the test surface's default fold.
      await tester.ensureVisible(find.text('Mark as purchased'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark as purchased'));
      await tester.pumpAndSettle();

      expect(find.text('Added to your purchases'), findsOneWidget);

      // Advance well past the SnackBar's own 4s `duration` (and well
      // short of `ListDetailCubit.undoDelay`, which is unrelated to this
      // SnackBar) and let its exit animation finish.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      expect(
        find.text('Added to your purchases'),
        findsNothing,
        reason:
            'the purchase SnackBar must auto-dismiss on its own — this is '
            'what broke when it was shown from inside the closing sheet '
            'instead of from the screen',
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'pops back to Lists when the open list is deleted from under it',
    (tester) async {
      // Cubit-independent: goes through the real router + repository
      // instead of driving `ListDetailCubit` directly, so it exercises
      // the same push-then-disappear path a real device would hit when
      // the partner deletes the list while it's open.
      late ShoppingList list;
      await tester.runAsync(
        () => getIt<ListsRepository>()
            .createList(name: 'Groceries', type: ListType.simple)
            .then((ShoppingList created) => list = created),
      );

      final _TestRouter router = _TestRouter();
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router.config(),
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Groceries'), findsOneWidget);

      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();

      // Now on the detail screen; the Lists screen behind it is off the
      // visible tree.
      expect(find.text('Add item'), findsOneWidget);

      await tester.runAsync(() => getIt<ListsRepository>().deleteList(list.id));

      // Bounded pumps instead of `pumpAndSettle`: this asserts the pop
      // actually happens within a fixed number of frames rather than
      // relying on the tree settling into stillness on its own.
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Back on the Lists screen. The deleted list itself is gone too
      // (this went through the real repository), so it shows the empty
      // state rather than the "Groceries" card again.
      expect(find.text('Add item'), findsNothing);
      expect(find.text('Lists'), findsOneWidget);
      expect(find.text('No lists yet'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
