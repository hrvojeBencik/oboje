import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/features/lists/presentation/bloc/lists_cubit.dart';
import 'package:oboje_app/features/lists/presentation/screens/lists_screen.dart';

void main() {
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

  Future<void> pumpLists(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ListsScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Disposing ListsScreen's BlocProvider (by pumping something else in its
  // place) cancels ListsCubit's drift stream subscription, which schedules
  // drift's own real `Timer.run` to keep the query cache alive a beat longer
  // (see the comment at `StreamQueryStore.markAsClosed`). The test framework
  // disposes the tree itself once the test body returns, but only pumps with
  // no explicit duration afterwards, which never calls `elapse()` and so
  // never fires that timer — tripping its own end-of-test "no pending
  // timers" check. Disposing (and pumping a real duration) ourselves here,
  // as the last thing the test body does, fires it while we're still in
  // control, so there's nothing left for that automatic disposal to trip on.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('shows an existing list as a card', (tester) async {
    // `createList` does real async work (a Drift/sqlite3 FFI round trip)
    // that never resolves under the fake-async zone `testWidgets` runs in
    // unless it runs for real via `runAsync` — without this the awaited
    // Future simply never completes and the test hangs forever instead of
    // failing.
    final ListsRepository repository = getIt<ListsRepository>();
    await tester.runAsync(
      () => repository.createList(name: 'Groceries', type: ListType.simple),
    );

    await pumpLists(tester);

    expect(find.text('Groceries'), findsOneWidget);
    // The simple/complex badge is gone (ListCard README).
    expect(find.text('Simple'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('empty state has a New list action that opens the sheet', (
    tester,
  ) async {
    await pumpLists(tester);

    expect(find.text('No lists yet'), findsOneWidget);

    await tester.tap(find.text('New list'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('tapping + fills the new list sheet and Create adds a card', (
    tester,
  ) async {
    await pumpLists(tester);

    // The header plus (the empty state's button carries one too).
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Weekend chores');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Weekend chores'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('picking a template fills the sheet and Create adds the list '
      'with its items', (tester) async {
    await pumpLists(tester);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('template_tripPacking')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Trip packing',
    );
    expect(find.text('Passports'), findsOneWidget, reason: 'preview');

    await tester.ensureVisible(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Trip packing'), findsOneWidget);

    final ListsRepository repository = getIt<ListsRepository>();
    List<ListItem> items = const <ListItem>[];
    await tester.runAsync(() async {
      final String id = (await repository.watchLists().first).single.id;
      items = await repository.watchItems(id).first;
    });
    expect(items.first.text, 'Passports');
    expect(items.length, greaterThanOrEqualTo(6));

    await disposeTree(tester);
  });

  testWidgets('tapping the picked template again clears the name it filled', (
    tester,
  ) async {
    await pumpLists(tester);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('template_hosting')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('template_hosting')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );

    await disposeTree(tester);
  });

  testWidgets('swipe-delete a list shows undo and Undo restores it', (
    tester,
  ) async {
    final ListsRepository repository = getIt<ListsRepository>();
    await tester.runAsync(
      () => repository.createList(name: 'Groceries', type: ListType.simple),
    );

    await pumpLists(tester);
    expect(find.text('Groceries'), findsOneWidget);

    await tester.drag(find.text('Groceries'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('List deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Groceries'), findsOneWidget);
    expect(
      find.text('List deleted'),
      findsNothing,
      reason:
          'the SnackBar must disappear immediately once Undo is tapped, '
          'not linger until its own duration elapses',
    );

    await disposeTree(tester);
  });

  testWidgets('the undo SnackBar always disappears before ListsCubit.undoDelay '
      'elapses, so Undo can never be tapped after the delete already fired', (
    tester,
  ) async {
    final ListsRepository repository = getIt<ListsRepository>();
    await tester.runAsync(
      () => repository.createList(name: 'Groceries', type: ListType.simple),
    );

    await pumpLists(tester);

    await tester.drag(find.text('Groceries'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    final SnackBar snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(
      snackBar.duration,
      lessThan(ListsCubit.undoDelay),
      reason:
          'the SnackBar must hide well before the deferred delete fires, '
          'otherwise "Undo" can still be visible (and tappable) after the '
          'repository delete already ran',
    );

    await disposeTree(tester);
  });

  group('reordering', () {
    ScrollPosition position(WidgetTester tester) => tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          ),
        )
        .position;

    double largeOpacity(WidgetTester tester) => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byKey(const Key('appLargeTitle')),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

    Future<void> createLists(WidgetTester tester, List<String> names) async {
      final ListsRepository repository = getIt<ListsRepository>();
      await tester.runAsync(() async {
        for (final String name in names) {
          await repository.createList(name: name, type: ListType.simple);
        }
      });
    }

    Future<List<String>> storedOrder(WidgetTester tester) async {
      late List<String> names;
      await tester.runAsync(() async {
        final lists = await getIt<ListsRepository>().watchLists().first;
        names = [for (final l in lists) l.name];
      });
      return names;
    }

    testWidgets('long-press drag of the second card above the first reorders '
        'them and never moves the page or the large title', (tester) async {
      await createLists(tester, ['Shopping', 'Renovation']);
      await pumpLists(tester);
      expect(
        tester.getTopLeft(find.text('Shopping')).dy,
        lessThan(tester.getTopLeft(find.text('Renovation')).dy),
      );
      final double titleTop = tester
          .getTopLeft(find.byKey(const Key('appLargeTitleBlock')))
          .dy;

      void expectStill() {
        expect(position(tester).pixels, 0);
        expect(largeOpacity(tester), 1);
        expect(
          tester.getTopLeft(find.byKey(const Key('appLargeTitleBlock'))).dy,
          titleTop,
        );
      }

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Renovation')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      expectStill();
      for (int i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 16));
        expectStill();
      }
      // Held near the top of a short list: still no scroll.
      await tester.pump(const Duration(milliseconds: 400));
      expectStill();
      await gesture.up();
      await tester.pumpAndSettle();
      expectStill();

      expect(
        tester.getTopLeft(find.text('Renovation')).dy,
        lessThan(tester.getTopLeft(find.text('Shopping')).dy),
      );
      expect(await storedOrder(tester), ['Renovation', 'Shopping']);
      await disposeTree(tester);
    });

    testWidgets('with many cards, dragging to the bottom edge auto-scrolls '
        'and the drop lands at the end', (tester) async {
      final List<String> names = [
        for (int i = 1; i <= 15; i++) 'List ${i.toString().padLeft(2, '0')}',
      ];
      await createLists(tester, names);
      await pumpLists(tester);
      expect(position(tester).maxScrollExtent, greaterThan(0));

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('List 01')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      final double bottom =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      await gesture.moveTo(Offset(200, bottom - 8));
      double last = position(tester).pixels;
      bool monotonic = true;
      for (int i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final double now = position(tester).pixels;
        if (now < last) monotonic = false;
        last = now;
      }
      expect(monotonic, isTrue, reason: 'auto-scroll must not jump back');
      expect(last, closeTo(position(tester).maxScrollExtent, 1));
      await gesture.up();
      await tester.pumpAndSettle();

      final List<String> order = await storedOrder(tester);
      expect(order.last, 'List 01');
      expect(order.sublist(0, 14), names.sublist(1));
      await disposeTree(tester);
    });
  });
}
