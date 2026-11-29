import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_photo_picker.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/attachments/data/attachment_files.dart';
import 'package:oboje_app/features/attachments/data/photo_picker.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/features/lists/presentation/bloc/item_detail_cubit.dart';
import 'package:oboje_app/features/lists/presentation/widgets/item_detail_sheet.dart';
import 'package:oboje_app/features/lists/presentation/widgets/item_property_pickers.dart'
    show DueDatePresets, isSameDate;
import 'package:oboje_app/shared/widgets/app_amount_numpad.dart';

import '../../../../support/plus_test_support.dart';

/// A minimal valid 1x1 transparent PNG, small enough to embed inline (same
/// fixture `FakePhotoPicker` uses).
final List<int> _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8A'
  'AQUBAScY42YAAAAASUVORK5CYII=',
);

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    usePlus(plus: true);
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

  // See `lists_screen_test.dart` for why the tree is disposed explicitly
  // (drift's own cleanup `Timer` on stream cancellation) instead of
  // relying on the test framework's automatic teardown.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<ListItem> seed(
    WidgetTester tester, {
    String text = 'Tiles for shower wall',
    Future<void> Function(ListsRepository lists, ListItem item)? prepare,
  }) async {
    late ListItem item;
    // Real Drift/sqlite3 FFI round trips, same as `lists_screen_test`.
    await tester.runAsync(() async {
      final ListsRepository lists = getIt<ListsRepository>();
      final ShoppingList list = await lists.createList(
        name: 'Bathroom renovation',
        type: ListType.complex,
      );
      item = await lists.addItem(list.id, text);
      await prepare?.call(lists, item);
    });
    return item;
  }

  Future<void> open(WidgetTester tester, String itemId) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showItemDetailSheet(context, itemId),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  /// Lets real database work finish and the streams reach the tree.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<ListItem?> stored(WidgetTester tester, String id) async =>
      (await tester.runAsync<ListItem?>(
        () => getIt<ListsRepository>().watchItem(id).first,
      ));

  test('due date presets: today, tomorrow, the coming Saturday and Monday', () {
    // Wednesday 18 November 2026.
    final DueDatePresets wed = DueDatePresets.of(DateTime(2026, 11, 18, 15));
    expect(wed.today, DateTime(2026, 11, 18));
    expect(wed.tomorrow, DateTime(2026, 11, 19));
    expect(wed.weekend, DateTime(2026, 11, 21));
    expect(wed.nextWeek, DateTime(2026, 11, 23));
    // On Saturday the weekend is today; next week is the coming Monday.
    final DueDatePresets sat = DueDatePresets.of(DateTime(2026, 11, 21));
    expect(sat.weekend, DateTime(2026, 11, 21));
    expect(sat.nextWeek, DateTime(2026, 11, 23));
    // Sunday: weekend is today, Monday is tomorrow.
    final DueDatePresets sun = DueDatePresets.of(DateTime(2026, 11, 22));
    expect(sun.weekend, DateTime(2026, 11, 22));
    expect(sun.nextWeek, DateTime(2026, 11, 23));
  });

  testWidgets(
    'shows the title, notes, value chips and photo, and does not raise the '
    'keyboard',
    (tester) async {
      final ListItem item = await seed(
        tester,
        prepare: (lists, item) async {
          await lists.updateItem(
            item.id,
            description: 'Matte white 30x60',
            url: 'bauhaus.rs/tiles-matte-white',
            dueDate: DateTime.utc(2026, 9, 20),
            estimatedCost: 32000,
            assignedTo: 'u1',
          );
          final Directory tempDir = await Directory.systemTemp.createTemp(
            'item_detail_sheet_test_',
          );
          final File photo = File('${tempDir.path}/a1.png');
          await photo.writeAsBytes(_tinyPng);
          final now = DateTime.utc(2026, 1, 1);
          await getIt<AppDatabase>().attachmentsDao.insertLocal(
            AttachmentsCompanion.insert(
              id: 'a1',
              partnershipId: 'p1',
              createdBy: 'u1',
              createdAt: now,
              updatedAt: now,
              parentType: AttachmentParent.listItem,
              parentId: item.id,
              width: 1,
              height: 1,
              position: 0,
              localPath: Value(photo.path),
            ),
          );
        },
      );
      await open(tester, item.id);

      expect(find.text('Tiles for shower wall'), findsOneWidget);
      expect(find.text('Matte white 30x60'), findsOneWidget);
      expect(find.text('20 Sep 2026'), findsOneWidget);
      expect(find.text('€320,00'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Link'), findsOneWidget);
      expect(find.text('Mark as purchased'), findsOneWidget);
      expect(find.byKey(const Key('itemDeleteButton')), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // Nothing is focused, so no keyboard.
      final Iterable<EditableText> editables = tester.widgetList(
        find.byType(EditableText),
      );
      expect(editables.where((e) => e.focusNode.hasFocus), isEmpty);

      await disposeTree(tester);
    },
  );

  testWidgets('empty properties show their muted labels', (tester) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    expect(find.text('Due date'), findsOneWidget);
    expect(find.text('Assignee'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Add notes'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the assignee chip shows the real display name', (tester) async {
    final ListItem item = await seed(
      tester,
      prepare: (lists, item) async {
        await lists.updateItem(item.id, assignedTo: 'u1');
        final now = DateTime.utc(2026, 1, 1);
        await getIt<AppDatabase>().partnershipDao.applyRemoteProfile(
          ProfileRow(userId: 'u1', displayName: 'Mia', updatedAt: now),
        );
      },
    );
    await open(tester, item.id);
    await settle(tester);

    expect(find.text('Mia'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('a purchased item shows the Purchased chip', (tester) async {
    final ListItem item = await seed(
      tester,
      prepare: (lists, item) async {
        await lists.updateItem(item.id, estimatedCost: 18000);
        await lists.markPurchased(item.id, purchased: true);
      },
    );
    await open(tester, item.id);

    expect(find.text('Purchased'), findsOneWidget);
    expect(find.text('Mark as purchased'), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('choosing Tomorrow in the due picker sets the date', (
    tester,
  ) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    await tester.tap(find.byKey(const Key('dueChip')));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This weekend'), findsOneWidget);
    expect(find.text('Next week'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('due-Tomorrow')));
    await tester.pumpAndSettle();
    await settle(tester);

    final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
    final ListItem? saved = await stored(tester, item.id);
    expect(isSameDate(saved!.dueDate!.toLocal(), tomorrow), isTrue);
    expect(find.text('Tomorrow'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the Pick a date row opens the calendar', (tester) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    await tester.tap(find.byKey(const Key('dueChip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('due-calendar')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await disposeTree(tester);
  });

  testWidgets('choosing Partner in the assignee picker assigns the partner', (
    tester,
  ) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    await tester.tap(find.byKey(const Key('assigneeChip')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Partner'));
    await tester.pumpAndSettle();
    await settle(tester);

    expect((await stored(tester, item.id))!.assignedTo, 'u2');
    await disposeTree(tester);
  });

  testWidgets('on their own there is nobody to assign to', (tester) async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: null,
      currency: 'EUR',
      user1Id: 'u1',
    );
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    expect(find.byKey(const Key('assigneeChip')), findsNothing);
    expect(find.byKey(const Key('dueChip')), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the Price chip opens the amount numpad', (tester) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    await tester.tap(find.byKey(const Key('priceChip')));
    await tester.pumpAndSettle();
    expect(find.byType(AppAmountNumpad), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    'typing in the notes saves by itself, debounced, with a Saved caption',
    (tester) async {
      ItemDetailCubit.saveDelay = const Duration(milliseconds: 100);
      addTearDown(
        () => ItemDetailCubit.saveDelay = const Duration(milliseconds: 500),
      );
      final ListItem item = await seed(tester);
      await open(tester, item.id);

      double savedOpacity() => tester
          .widget<AnimatedOpacity>(find.byKey(const Key('itemSavedBadge')))
          .opacity;
      expect(savedOpacity(), 0);

      await tester.tap(find.byKey(const Key('itemNotesField')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('itemNotesField')), 'Mat');
      await tester.enterText(find.byKey(const Key('itemNotesField')), 'Matte');
      // Not saved before the debounce elapses.
      expect((await stored(tester, item.id))!.description, isNull);

      await tester.pump(const Duration(milliseconds: 150));
      await settle(tester);

      expect((await stored(tester, item.id))!.description, 'Matte');
      expect(savedOpacity(), 1);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(savedOpacity(), 0);

      await disposeTree(tester);
    },
  );

  testWidgets('Delete asks first, then removes the item and closes', (
    tester,
  ) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    await tester.tap(find.byKey(const Key('itemDeleteButton')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this item?'), findsOneWidget);
    // Cancelling keeps it.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await stored(tester, item.id), isNotNull);

    await tester.tap(find.byKey(const Key('itemDeleteButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await settle(tester);
    await tester.pumpAndSettle();

    expect(await stored(tester, item.id), isNull);
    expect(find.byKey(const Key('itemTitleField')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('the checkbox toggles the item', (tester) async {
    final ListItem item = await seed(tester);
    await open(tester, item.id);

    await tester.tap(find.byKey(const Key('itemCheckButton')));
    await tester.pump();
    await settle(tester);

    expect((await stored(tester, item.id))!.isChecked, isTrue);
    await disposeTree(tester);
  });

  testWidgets(
    'choosing "Choose from library" from the add-photo tile picks a photo '
    'and shows it in the gallery',
    (tester) async {
      late ListItem item;
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        final ShoppingList list = await lists.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        item = await lists.addItem(list.id, 'Tiles for shower wall');

        // `AttachmentFiles` normally resolves the real app documents dir
        // via `path_provider`, a platform channel plain `flutter_test` has
        // no handler for; swap in a temp-dir-backed instance first.
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'item_detail_sheet_test_attachments_',
        );
        getIt.unregister<AttachmentFiles>();
        getIt.registerLazySingleton<AttachmentFiles>(
          () => AttachmentFiles(dirProvider: () async => tempDir),
        );
      });
      await open(tester, item.id);

      // Opens the Camera/Library action sheet.
      await tester.tap(find.byIcon(Icons.camera_alt_outlined).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose from library'));
      await tester.pump();

      // Real file writes and a real image decode need the real event loop;
      // alternate short real waits with pumps until the thumbnail shows.
      for (var i = 0; i < 200 && find.byType(Image).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      final FakePhotoPicker picker = getIt<PhotoPicker>() as FakePhotoPicker;
      expect(picker.lastSource, ImageSource.gallery);
      expect(find.byType(Image), findsOneWidget);

      await disposeTree(tester);
    },
  );
}
