import 'package:flutter/foundation.dart';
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
import 'package:twogether_app/features/lists/presentation/screens/shopping_mode_screen.dart';
import 'package:twogether_app/features/lists/presentation/widgets/shopping_item_row.dart';

import '../../../../support/haptics_recorder.dart';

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

  Future<ShoppingList> pumpShopping(
    WidgetTester tester, {
    List<String> items = const <String>['Bread', 'Milk', 'Eggs'],
    ListType type = ListType.simple,
    bool reduceMotion = false,
    Future<void> Function(ShoppingList list)? seed,
  }) async {
    late ShoppingList list;
    await tester.runAsync(() async {
      final ListsRepository repo = getIt<ListsRepository>();
      list = await repo.createList(name: 'Weekly shop', type: type);
      for (final String text in items) {
        await repo.addItem(list.id, text);
      }
      await seed?.call(list);
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: ShoppingModeScreen(listId: list.id),
      ),
    );
    await tester.pumpAndSettle();
    return list;
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  // Rows only: suggestion chips below also show checked items' texts.
  Finder rowOf(String text) => find.descendant(
    of: find.byType(ShoppingItemRow),
    matching: find.text(text),
  );

  double top(WidgetTester tester, String text) => tester
      .getTopLeft(text == 'In the cart' ? find.text(text) : rowOf(text))
      .dy;

  testWidgets('shows name, progress and big rows', (tester) async {
    await pumpShopping(tester);

    expect(find.text('Weekly shop'), findsOneWidget);
    expect(find.text('0 of 3'), findsOneWidget);
    expect(find.text('In the cart'), findsNothing);
    expect(find.text('All done'), findsNothing);
    for (final String t in ['Bread', 'Milk', 'Eggs']) {
      final Rect row = tester.getRect(
        find
            .ancestor(of: rowOf(t), matching: find.byType(ConstrainedBox))
            .first,
      );
      expect(row.height, greaterThanOrEqualTo(56));
    }

    await disposeTree(tester);
  });

  testWidgets(
    'checking moves the item under "In the cart"; tap again moves it back',
    (tester) async {
      await pumpShopping(tester);

      await tester.tap(rowOf('Bread'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 3'), findsOneWidget);
      expect(find.text('In the cart'), findsOneWidget);
      expect(top(tester, 'Bread'), greaterThan(top(tester, 'In the cart')));
      expect(top(tester, 'Milk'), lessThan(top(tester, 'In the cart')));
      expect(top(tester, 'Eggs'), lessThan(top(tester, 'In the cart')));

      await tester.tap(rowOf('Bread'));
      await tester.pumpAndSettle();

      expect(find.text('0 of 3'), findsOneWidget);
      expect(find.text('In the cart'), findsNothing);
      expect(top(tester, 'Bread'), lessThan(top(tester, 'Eggs')));

      await disposeTree(tester);
    },
  );

  testWidgets('the move is animated, and instant with reduced motion', (
    tester,
  ) async {
    await pumpShopping(tester);
    await tester.tap(rowOf('Bread'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // Mid-flight: the leaving row and the arriving row coexist.
    expect(rowOf('Bread'), findsNWidgets(2));
    await tester.pumpAndSettle();
    expect(rowOf('Bread'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('reduced motion: the row moves without any in-between frame', (
    tester,
  ) async {
    await pumpShopping(tester, reduceMotion: true);
    await tester.tap(rowOf('Bread'));
    // Let the database stream deliver, without advancing animations.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(rowOf('Bread'), findsOneWidget);
    expect(find.text('In the cart'), findsOneWidget);
    await disposeTree(tester);
  });

  testWidgets('completion shows All done, Finish and one success haptic', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pumpShopping(tester, items: const <String>['Bread', 'Milk']);

    await tester.tap(rowOf('Bread'));
    await tester.pumpAndSettle();
    expect(find.text('All done'), findsNothing);
    expect(find.text('Finish'), findsNothing);

    await tester.tap(rowOf('Milk'));
    await tester.pumpAndSettle();

    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('All done'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
    expect(
      haptics.where(
        (String h) => h == 'HapticFeedbackType.successNotification',
      ),
      hasLength(1),
    );
    expect(
      haptics.where((String h) => h == 'HapticFeedbackType.mediumImpact'),
      hasLength(2),
    );

    // Nothing fires again while it stays complete.
    await tester.pump(const Duration(seconds: 1));
    expect(
      haptics.where(
        (String h) => h == 'HapticFeedbackType.successNotification',
      ),
      hasLength(1),
    );

    // Un-checking leaves the completion state.
    await tester.tap(rowOf('Milk'));
    await tester.pumpAndSettle();
    expect(find.text('All done'), findsNothing);
    expect(find.text('Finish'), findsNothing);

    await disposeTree(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('opening an already finished list fires no success haptic', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pumpShopping(
      tester,
      items: const <String>['Bread'],
      seed: (ShoppingList list) async {
        final ListsRepository repo = getIt<ListsRepository>();
        final List<ListItem> items = await repo.watchItems(list.id).first;
        await repo.setChecked(items.single.id, true);
      },
    );
    expect(find.text('All done'), findsOneWidget);
    expect(haptics, isEmpty);
    await disposeTree(tester);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('quick add puts a new unchecked item at the top section', (
    tester,
  ) async {
    await pumpShopping(tester, items: const <String>['Bread']);
    await tester.tap(rowOf('Bread'));
    await tester.pumpAndSettle();
    expect(find.text('All done'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Butter');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(rowOf('Butter'), findsOneWidget);
    expect(find.text('All done'), findsNothing);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(top(tester, 'Butter'), lessThan(top(tester, 'In the cart')));

    await disposeTree(tester);
  });

  testWidgets('complex lists show the price on the right', (tester) async {
    await pumpShopping(
      tester,
      type: ListType.complex,
      items: const <String>['Tiles'],
      seed: (ShoppingList list) async {
        final ListsRepository repo = getIt<ListsRepository>();
        final List<ListItem> items = await repo.watchItems(list.id).first;
        await repo.updateItem(items.single.id, estimatedCost: 1250);
      },
    );
    expect(find.textContaining('12,50'), findsOneWidget);
    await disposeTree(tester);
  });
}
