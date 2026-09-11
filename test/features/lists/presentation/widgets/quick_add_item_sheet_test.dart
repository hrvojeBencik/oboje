import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/session/last_used_list.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/widgets/quick_add_item_sheet.dart';
import 'package:twogether_app/shared/widgets/app_chip.dart';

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

  Future<void> pumpSheetOpener(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showQuickAddItemSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows a chip per list, most-recently-used preselected, and adding '
    'an item puts it in the selected list',
    (tester) async {
      // Real Drift/sqlite3 FFI round trips, same as `lists_screen_test`.
      late ShoppingList groceries;
      late ShoppingList renovation;
      await tester.runAsync(() async {
        final ListsRepository repository = getIt<ListsRepository>();
        groceries = await repository.createList(
          name: 'Groceries',
          type: ListType.simple,
        );
        renovation = await repository.createList(
          name: 'Bathroom renovation',
          type: ListType.complex,
        );
      });
      getIt<LastUsedList>().set(renovation.id);

      await pumpSheetOpener(tester);

      expect(find.text(groceries.name), findsOneWidget);
      expect(find.text(renovation.name), findsOneWidget);

      final AppChip selectedChip = tester.widget<AppChip>(
        find.ancestor(
          of: find.text(renovation.name),
          matching: find.byType(AppChip),
        ),
      );
      expect(selectedChip.selected, isTrue);
      final AppChip otherChip = tester.widget<AppChip>(
        find.ancestor(
          of: find.text(groceries.name),
          matching: find.byType(AppChip),
        ),
      );
      expect(otherChip.selected, isFalse);

      await tester.enterText(find.byType(TextField), 'Grout');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      List<ListItem> renovationItems = const <ListItem>[];
      List<ListItem> groceriesItems = const <ListItem>[];
      await tester.runAsync(() async {
        final ListsRepository repository = getIt<ListsRepository>();
        renovationItems = await repository.watchItems(renovation.id).first;
        groceriesItems = await repository.watchItems(groceries.id).first;
      });
      expect(renovationItems.any((ListItem i) => i.text == 'Grout'), isTrue);
      expect(groceriesItems.any((ListItem i) => i.text == 'Grout'), isFalse);

      expect(find.text('Added to Bathroom renovation'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets('offers to create a list first when there are no lists yet', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    expect(find.text('Create a list first'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await disposeTree(tester);
  });
}
