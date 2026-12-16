import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_photo_picker.dart';
import 'package:oboje_app/core/testing/fake_text_recognizer.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/attachments/data/photo_picker.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/features/lists/presentation/bloc/list_detail_cubit.dart';
import 'package:oboje_app/features/lists/presentation/screens/list_detail_screen.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';
import 'package:oboje_app/features/scan/domain/text_recognizer.dart';
import 'package:oboje_app/features/scan/presentation/widgets/scan_list_review_sheet.dart';

import '../../../../support/plus_test_support.dart';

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
  // `ListDetailCubit.undoDelay` is left at its real 8s default here (unlike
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
    int? budgetMinor,
    Future<void> Function(ShoppingList list)? seed,
  }) async {
    late ShoppingList list;
    // Real Drift/sqlite3 FFI round trip: needs `runAsync` under the
    // fake-async zone `testWidgets` runs in, same as `lists_screen_test`.
    await tester.runAsync(
      () => getIt<ListsRepository>()
          .createList(name: 'Groceries', type: type, budgetMinor: budgetMinor)
          .then((ShoppingList created) async {
            list = created;
            await seed?.call(created);
          }),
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

  testWidgets('shows no budget bar when the list has no budget', (
    tester,
  ) async {
    await pumpDetail(tester, type: ListType.complex);
    expect(find.byKey(const Key('listDetailBudgetBar')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('shows the budget bar with spent and remaining when set', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      type: ListType.complex,
      budgetMinor: 100000,
      seed: (ShoppingList list) async {
        final ListsRepository repo = getIt<ListsRepository>();
        final ListItem a = await repo.addItem(list.id, 'Tiles');
        await repo.updateItem(a.id, estimatedCost: 30000);
        await repo.setChecked(a.id, true);
        final ListItem b = await repo.addItem(list.id, 'Sink');
        await repo.updateItem(b.id, estimatedCost: 20000);
      },
    );
    expect(find.byKey(const Key('listDetailBudgetBar')), findsOneWidget);
    expect(find.text('€300,00'), findsWidgets); // spent
    expect(find.text('€500,00 left'), findsOneWidget); // 1000 - 500 planned
    await disposeTree(tester);
  });

  testWidgets(
    'free: an existing budget stays visible, editing it opens the paywall '
    'on the budgets benefit',
    (tester) async {
      usePlus(plus: false);
      await pumpDetail(tester, type: ListType.complex, budgetMinor: 100000);
      expect(find.byKey(const Key('listDetailBudgetBar')), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Edit budget'),
            matching: find.byType(PopupMenuItem<String>),
          ),
          matching: find.byKey(const Key('plusBadge')),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Edit budget'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
      final double budgets = tester
          .getTopLeft(find.byKey(const Key('plusBenefit_budgets')))
          .dy;
      final double photos = tester
          .getTopLeft(find.byKey(const Key('plusBenefit_photos')))
          .dy;
      expect(budgets, lessThan(photos));
      // No amount editor was opened, the budget is untouched.
      expect(find.text('Remove budget'), findsNothing);

      await tester.tap(find.byKey(const Key('plusCloseButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('listDetailBudgetBar')), findsOneWidget);
      await disposeTree(tester);
    },
  );

  testWidgets('plus: editing the budget opens the amount editor', (
    tester,
  ) async {
    usePlus(plus: true);
    await pumpDetail(tester, type: ListType.complex, budgetMinor: 100000);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('plusBadge')), findsNothing);
    await tester.tap(find.text('Edit budget'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plusHeroTitle')), findsNothing);
    expect(find.text('Remove budget'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('the budget bar says how far over budget the plan is', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      type: ListType.complex,
      budgetMinor: 10000,
      seed: (ShoppingList list) async {
        final ListItem a = await getIt<ListsRepository>().addItem(
          list.id,
          'Oven',
        );
        await getIt<ListsRepository>().updateItem(a.id, estimatedCost: 12000);
      },
    );
    expect(find.text('€20,00 over budget'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('long-press drag reorders items inside the one scroll view', (
    tester,
  ) async {
    await pumpDetail(tester);
    await addItem(tester, 'Bread');
    await addItem(tester, 'Milk');
    await addItem(tester, 'Eggs');

    final ScrollableState scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.text('Bread')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    for (int i = 0; i < 6; i++) {
      await g.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 16));
      expect(scrollable.position.pixels, 0);
    }
    await g.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Bread was dragged two rows down: Milk, Eggs, Bread.
    final double milk = tester.getTopLeft(find.text('Milk')).dy;
    final double eggs = tester.getTopLeft(find.text('Eggs')).dy;
    final double bread = tester.getTopLeft(find.text('Bread')).dy;
    expect(milk, lessThan(eggs));
    expect(eggs, lessThan(bread));
    await disposeTree(tester);
  });

  testWidgets('Start shopping shows only while something is unchecked', (
    tester,
  ) async {
    await pumpDetail(tester);
    expect(find.byKey(const Key('startShoppingButton')), findsNothing);

    await addItem(tester, 'Bread');
    expect(find.text('Start shopping'), findsOneWidget);

    await tester.tap(find.text('Bread'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('startShoppingButton')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets(
    'typing swaps the scan button for an add button that adds the item',
    (tester) async {
      await pumpDetail(tester);
      expect(find.byKey(const Key('scanListButton')), findsOneWidget);
      expect(find.byKey(const Key('addItemButton')), findsNothing);

      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Milk');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('addItemButton')), findsOneWidget);
      expect(find.byKey(const Key('scanListButton')), findsNothing);

      await tester.tap(find.byKey(const Key('addItemButton')));
      await tester.pumpAndSettle();
      expect(find.text('Milk'), findsOneWidget);
      // The field is empty again, so the scan button is back.
      expect(find.byKey(const Key('scanListButton')), findsOneWidget);
      expect(find.byKey(const Key('addItemButton')), findsNothing);
      await disposeTree(tester);
    },
  );

  group('scan a list', () {
    testWidgets('free: tapping Scan a list opens the paywall on scan benefit', (
      tester,
    ) async {
      usePlus(plus: false);
      await pumpDetail(tester);

      await tester.tap(find.byKey(const Key('scanListButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
      final double scan = tester
          .getTopLeft(find.byKey(const Key('plusBenefit_scan')))
          .dy;
      final double photos = tester
          .getTopLeft(find.byKey(const Key('plusBenefit_photos')))
          .dy;
      expect(scan, lessThan(photos));
      expect(find.text('Take photo'), findsNothing);

      await tester.tap(find.byKey(const Key('plusCloseButton')));
      await tester.pumpAndSettle();
      await disposeTree(tester);
    });

    testWidgets(
      'plus: scanning from add bar reviews items, adds them in order and deletes temp photo',
      (tester) async {
        usePlus(plus: true);
        final FakeTextRecognizer recognizer =
            getIt<TextRecognizer>() as FakeTextRecognizer;
        recognizer.lines = const <RecognizedLine>[
          RecognizedLine('Groceries'),
          RecognizedLine('1. Milk'),
          RecognizedLine('2. Eggs'),
        ];

        final ShoppingList list = await pumpDetail(tester);

        await tester.tap(find.byKey(const Key('scanListButton')));
        await tester.pumpAndSettle();
        expect(find.text('Choose from library'), findsOneWidget);

        await tester.tap(find.text('Choose from library'));
        await tester.pump();
        for (
          int i = 0;
          i < 100 &&
              find.byKey(const Key('scanListAddButton')).evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(find.byType(ScanListReviewSheet), findsOneWidget);
        expect(find.text('Add 2 items'), findsOneWidget);
        expect(
          (getIt<PhotoPicker>() as FakePhotoPicker).lastSource,
          ImageSource.gallery,
        );
        // The temporary list photo is deleted after recognition.
        expect(recognizer.lastPath, isNotNull);
        expect(File(recognizer.lastPath!).existsSync(), isFalse);

        await tester.tap(find.byKey(const Key('scanListAddButton')));
        await tester.pumpAndSettle();

        expect(find.byType(ScanListReviewSheet), findsNothing);
        expect(find.text('Milk'), findsOneWidget);
        expect(find.text('Eggs'), findsOneWidget);

        late List<ListItem> items;
        await tester.runAsync(() async {
          items = await getIt<ListsRepository>().watchItems(list.id).first;
        });
        expect(items.map((ListItem i) => i.text), <String>['Milk', 'Eggs']);

        await disposeTree(tester);
      },
    );

    testWidgets('plus: Scan a list is also available in the overflow menu', (
      tester,
    ) async {
      usePlus(plus: true);
      (getIt<TextRecognizer>() as FakeTextRecognizer).lines = const [
        RecognizedLine('Apples'),
      ];
      await pumpDetail(tester);

      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan a list'));
      await tester.pumpAndSettle();

      expect(find.text('Take photo'), findsOneWidget);
      await tester.tap(find.text('Take photo'));
      await tester.pump();
      for (
        int i = 0;
        i < 100 &&
            find.byKey(const Key('scanListAddButton')).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('Add 1 item'), findsOneWidget);
      await tester.tap(find.byKey(const Key('scanListAddButton')));
      await tester.pumpAndSettle();
      expect(find.text('Apples'), findsOneWidget);

      await disposeTree(tester);
    });

    testWidgets('cancelling the photo picker does not open the review sheet', (
      tester,
    ) async {
      usePlus(plus: true);
      (getIt<PhotoPicker>() as FakePhotoPicker).cancelNext();
      await pumpDetail(tester);

      await tester.tap(find.byKey(const Key('scanListButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await tester.pumpAndSettle();

      expect(find.byType(ScanListReviewSheet), findsNothing);
      await disposeTree(tester);
    });
  });
}
