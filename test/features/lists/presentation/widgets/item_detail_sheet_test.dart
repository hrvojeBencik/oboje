import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/widgets/item_detail_sheet.dart';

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
      expect(find.text('€ 320,00'), findsOneWidget);
      expect(find.text('Assigned to'), findsOneWidget);
      expect(find.text('Me'), findsOneWidget);
      expect(find.text('Partner'), findsOneWidget);
      expect(find.text('Nobody'), findsOneWidget);
      expect(find.text('Mark as purchased'), findsOneWidget);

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
}
