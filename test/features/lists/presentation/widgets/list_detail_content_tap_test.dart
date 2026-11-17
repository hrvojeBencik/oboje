import 'package:flutter/foundation.dart';
import 'package:twogether_app/features/lists/presentation/widgets/list_item_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/screens/list_detail_screen.dart';
import 'package:twogether_app/features/lists/presentation/widgets/item_detail_fields.dart';

/// Regression test for the bug where tapping a *pending* (unchecked) complex
/// item's text opened the wrong item's detail sheet (reproducibly the last
/// *done* item's sheet), in a list with several done items and one pending
/// item. The originally reported device symptom was traced to the reporting
/// agent tapping at screenshot-pixel coordinates instead of device points
/// (landing on the last done row); these tests remain as regression coverage
/// for the real tap wiring.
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

  // See `list_detail_screen_test.dart` for why the tree is disposed
  // explicitly instead of relying on automatic teardown.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets(
    'tapping the pending item C\'s text opens C\'s own detail sheet, not '
    'the last done item\'s',
    (tester) async {
      late ShoppingList list;
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        list = await lists.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        await lists.addItem(list.id, 'A');
        await lists.addItem(list.id, 'B');
        await lists.addItem(list.id, 'C');
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ListDetailScreen(listId: list.id),
        ),
      );
      await tester.pumpAndSettle();

      // Check A and B off through the real UI (checkbox tap), so the
      // widget tree actually goes through the unchecked -> done rebuild
      // transition, same as a real user checking off items one by one.
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('A'),
            matching: find.byType(Dismissible),
          ),
          matching: find.byKey(const Key('appCheckRowCheckbox')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('B'),
            matching: find.byType(Dismissible),
          ),
          matching: find.byKey(const Key('appCheckRowCheckbox')),
        ),
      );
      await tester.pumpAndSettle();

      // C is the only pending item, so it renders above the Done section.
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);

      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();

      // Read the sheet's own heading TextField controller directly, rather
      // than `find.text`, since B's row (a real, correctly-checked done
      // item) legitimately remains in the tree behind the sheet and would
      // make a plain `find.text('B')` check meaningless.
      final TextField heading = tester
          .widgetList<TextField>(
            find.descendant(
              of: find.byType(ItemDetailTitleField),
              matching: find.byType(TextField),
            ),
          )
          .first;
      expect(
        heading.controller!.text,
        'C',
        reason:
            'tapping C\'s text must open C\'s own detail sheet; it opened '
            'the sheet for "${heading.controller!.text}" instead',
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'tapping a middle pending item\'s text (not index 0) among several '
    'pending and several done items opens its own sheet',
    (tester) async {
      late ShoppingList list;
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        list = await lists.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        await lists.addItem(list.id, 'A');
        await lists.addItem(list.id, 'B');
        await lists.addItem(list.id, 'C');
        await lists.addItem(list.id, 'D');
        await lists.addItem(list.id, 'E');
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ListDetailScreen(listId: list.id),
        ),
      );
      await tester.pumpAndSettle();

      for (final String text in ['A', 'B']) {
        await tester.tap(
          find.descendant(
            of: find.ancestor(
              of: find.text(text),
              matching: find.byType(Dismissible),
            ),
            matching: find.byKey(const Key('appCheckRowCheckbox')),
          ),
        );
        await tester.pumpAndSettle();
      }

      // Pending items left: C (index 0), D (index 1), E (index 2). Tap D,
      // the middle one, not the first.
      expect(find.text('Done'), findsOneWidget);
      await tester.tap(find.text('D'));
      await tester.pumpAndSettle();

      final TextField heading = tester
          .widgetList<TextField>(
            find.descendant(
              of: find.byType(ItemDetailTitleField),
              matching: find.byType(TextField),
            ),
          )
          .first;
      expect(
        heading.controller!.text,
        'D',
        reason:
            'tapping D\'s text must open D\'s own detail sheet; it opened '
            'the sheet for "${heading.controller!.text}" instead',
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'items already checked at load, new item added through AddItemField '
    'with the keyboard open on iOS: tapping it opens its own sheet, and '
    'tapping a done item opens that item\'s sheet',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      // iPhone-sized surface (device points x3 dpr), same idea as
      // `email_auth_form_test.dart` / `add_transaction_sheet_test.dart`,
      // so nothing relevant is laid out off-screen.
      final Size originalSize = tester.view.physicalSize;
      final double originalRatio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.physicalSize = originalSize;
        tester.view.devicePixelRatio = originalRatio;
        tester.view.reset();
      });

      try {
        late ShoppingList list;
        await tester.runAsync(() async {
          final ListsRepository lists = getIt<ListsRepository>();
          list = await lists.createList(
            name: 'Bathroom renovation',
            type: ListType.complex,
          );
          final ListItem tiles = await lists.addItem(list.id, 'Tiles');
          final ListItem grout = await lists.addItem(list.id, 'Grout');
          final ListItem mirror = await lists.addItem(list.id, 'Mirror');
          // Items are already checked at load time (not toggled through
          // the UI), unlike the tests above.
          await lists.setChecked(tiles.id, true);
          await lists.setChecked(grout.id, true);
          await lists.setChecked(mirror.id, true);
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ListDetailScreen(listId: list.id),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Done'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ListItemRow),
            matching: find.text('Tiles'),
          ),
          findsOneWidget,
        );

        // Type the new item's text, then simulate the on-screen keyboard
        // being open (as it would be on a real device while typing into
        // the pinned AddItemField) before submitting it.
        await tester.enterText(find.byType(TextField), 'Lamp');
        tester.view.viewInsets = const FakeViewPadding(bottom: 900);
        await tester.pumpAndSettle();

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(find.text('Lamp'), findsOneWidget);

        await tester.tap(find.text('Lamp'));
        await tester.pumpAndSettle();

        // Read the sheet's own heading TextField controller directly,
        // rather than `find.text`, since Tiles/Grout/Mirror (real,
        // correctly-checked done items) legitimately remain in the tree
        // behind the sheet and would make a plain `find.text` check
        // meaningless.
        TextField heading = tester
            .widgetList<TextField>(
              find.descendant(
                of: find.byType(ItemDetailTitleField),
                matching: find.byType(TextField),
              ),
            )
            .first;
        expect(
          heading.controller!.text,
          'Lamp',
          reason:
              'tapping the newly-added Lamp must open its own detail '
              'sheet; it opened the sheet for '
              '"${heading.controller!.text}" instead',
        );

        Navigator.of(tester.element(find.byType(ItemDetailTitleField))).pop();
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(ListItemRow),
            matching: find.text('Tiles'),
          ),
        );
        await tester.pumpAndSettle();

        heading = tester
            .widgetList<TextField>(
              find.descendant(
                of: find.byType(ItemDetailTitleField),
                matching: find.byType(TextField),
              ),
            )
            .first;
        expect(
          heading.controller!.text,
          'Tiles',
          reason:
              'tapping the done item Tiles must open its own detail '
              'sheet; it opened the sheet for '
              '"${heading.controller!.text}" instead',
        );

        await disposeTree(tester);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
