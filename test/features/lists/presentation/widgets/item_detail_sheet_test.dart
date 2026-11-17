import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_photo_picker.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/attachments/data/attachment_files.dart';
import 'package:twogether_app/features/attachments/data/photo_picker.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/widgets/item_detail_sheet.dart';
import 'package:twogether_app/shared/widgets/app_amount_numpad.dart';

/// A minimal valid 1x1 transparent PNG, small enough to embed inline (same
/// fixture `FakePhotoPicker` uses).
final List<int> _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8A'
  'AQUBAScY42YAAAAASUVORK5CYII=',
);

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

  // See `lists_screen_test.dart` for why the tree is disposed explicitly
  // (drift's own cleanup `Timer` on stream cancellation) instead of
  // relying on the test framework's automatic teardown.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets(
    'renders every row for a complex item with photos, description, url, '
    'due date, cost and assignee',
    (tester) async {
      late ListItem item;
      // Real Drift/sqlite3 FFI round trips, same as `lists_screen_test`.
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        final ShoppingList list = await lists.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        item = await lists.addItem(list.id, 'Tiles for shower wall');
        await lists.updateItem(
          item.id,
          description: 'Matte white 30x60',
          url: 'bauhaus.rs/tiles-matte-white',
          dueDate: DateTime.utc(2026, 9, 20),
          estimatedCost: 32000,
          assignedTo: 'u1',
        );
        // Inserted directly through the DAO (bypassing `addFromPicker`,
        // which needs `path_provider`'s platform channel for the real
        // documents dir — unavailable under plain `flutter_test`) with a
        // real temp-file `localPath` so `AttachmentThumb`'s `Image.file`
        // has valid bytes to decode.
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
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showItemDetailSheet(context, item.id),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Tiles for shower wall'), findsOneWidget);
      expect(find.text('Matte white 30x60'), findsOneWidget);
      expect(find.text('bauhaus.rs/tiles-matte-white'), findsOneWidget);
      expect(find.text('Photos'), findsOneWidget);
      expect(find.text('Due date'), findsOneWidget);
      expect(find.text('20 Sep 2026'), findsOneWidget);
      expect(find.text('Estimated cost'), findsOneWidget);
      expect(find.text('€320,00'), findsOneWidget);
      expect(find.text('Assigned to'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Partner'), findsOneWidget);
      expect(find.text('Nobody'), findsOneWidget);
      expect(find.text('Mark as purchased'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'shows the real display names on the assignee chips once profiles '
    'are known',
    (tester) async {
      late ListItem item;
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        final ShoppingList list = await lists.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        item = await lists.addItem(list.id, 'Tiles for shower wall');
        await lists.updateItem(item.id, assignedTo: 'u1');
        final now = DateTime.utc(2026, 1, 1);
        final AppDatabase db = getIt<AppDatabase>();
        await db.partnershipDao.applyRemoteProfile(
          ProfileRow(userId: 'u1', displayName: 'Mia', updatedAt: now),
        );
        await db.partnershipDao.applyRemoteProfile(
          ProfileRow(userId: 'u2', displayName: 'Ana', updatedAt: now),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showItemDetailSheet(context, item.id),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('You'), findsNothing);
      expect(find.text('Partner'), findsNothing);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'long-pressing the URL field copies it and shows a "Copied" SnackBar',
    (tester) async {
      late ListItem item;
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        final ShoppingList list = await lists.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
        item = await lists.addItem(list.id, 'Tiles for shower wall');
        await lists.updateItem(item.id, url: 'bauhaus.rs/tiles-matte-white');
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showItemDetailSheet(context, item.id),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.longPress(find.byIcon(Icons.link));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Copied'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'shows "No due date" and the purchased/undo state when the item has '
    'no due date and is already purchased',
    (tester) async {
      late ListItem item;
      await tester.runAsync(() async {
        final ListsRepository lists = getIt<ListsRepository>();
        final ShoppingList list = await lists.createList(
          name: 'Renovation',
          type: ListType.complex,
        );
        item = await lists.addItem(list.id, 'Mirror cabinet');
        await lists.updateItem(item.id, estimatedCost: 18000);
        await lists.markPurchased(item.id, purchased: true);
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showItemDetailSheet(context, item.id),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('No due date'), findsOneWidget);
      expect(find.text('Purchased'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('Mark as purchased'), findsNothing);

      await disposeTree(tester);
    },
  );

  testWidgets('tapping the Due date row opens a date picker and tapping the '
      'Estimated cost row opens the amount numpad', (tester) async {
    late ListItem item;
    await tester.runAsync(() async {
      final ListsRepository lists = getIt<ListsRepository>();
      final ShoppingList list = await lists.createList(
        name: 'Bathroom renovation',
        type: ListType.complex,
      );
      item = await lists.addItem(list.id, 'Tiles for shower wall');
      await lists.updateItem(item.id, description: 'Matte white 30x60');
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showItemDetailSheet(context, item.id),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Due date'));
    await tester.pumpAndSettle();
    expect(
      find.byType(DatePickerDialog),
      findsOneWidget,
      reason: 'tapping the Due date row should open a date picker',
    );
    // Dismiss the date picker with its own Cancel button before moving
    // on, rather than an arbitrary barrier tap that could also dismiss
    // the sheet underneath it.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Estimated cost'));
    await tester.pumpAndSettle();
    expect(
      find.byType(AppAmountNumpad),
      findsOneWidget,
      reason: 'tapping the Estimated cost row should open the numpad',
    );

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

        // `AttachmentFiles` is registered for every environment (there is
        // no test double, unlike `AppDatabase`/`AttachmentStorage`/etc.)
        // and normally resolves the real app documents dir via
        // `path_provider`, a platform channel plain `flutter_test` has no
        // handler for. Swap in a temp-dir-backed instance before anything
        // resolves the lazy singleton, so `addFromPicker`'s real,
        // DI-wired path through `DriftAttachmentsRepository` can run
        // end-to-end here instead of only being reachable via mocks.
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'item_detail_sheet_test_attachments_',
        );
        getIt.unregister<AttachmentFiles>();
        getIt.registerLazySingleton<AttachmentFiles>(
          () => AttachmentFiles(dirProvider: () async => tempDir),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showItemDetailSheet(context, item.id),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Opens the Camera/Library action sheet.
      await tester.tap(find.byIcon(Icons.camera_alt_outlined).first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose from library'));
      await tester.pump();

      // `addFromPicker` does real `dart:io` file writes and a real
      // `dart:ui` image decode (see the `AttachmentFiles` override above),
      // which need the real event loop rather than `testWidgets`'
      // fake-async zone to ever complete, same as the other real-IO
      // round trips in this file. Alternate short real waits with pumps
      // so any real completions can flow back into the widget tree, until
      // the thumbnail shows (up to 10 s: the full suite runs in parallel).
      for (var i = 0; i < 200 && find.byType(Image).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      final FakePhotoPicker picker = getIt<PhotoPicker>() as FakePhotoPicker;
      expect(
        picker.lastSource,
        ImageSource.gallery,
        reason:
            '"Choose from library" should call AttachmentsRepository.'
            'addFromPicker(fromCamera: false), which picks from '
            'ImageSource.gallery',
      );
      expect(
        find.byType(Image),
        findsOneWidget,
        reason: 'a new attachment thumbnail should appear in the gallery',
      );

      await disposeTree(tester);
    },
  );
}
