import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:twogether_app/features/lists/presentation/screens/list_detail_screen.dart';

void main() {
  // `ListDetailCubit.undoDelay` is left at its real 4s default here (unlike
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
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Bread'), findsOneWidget);

    await disposeTree(tester);
  });
}
