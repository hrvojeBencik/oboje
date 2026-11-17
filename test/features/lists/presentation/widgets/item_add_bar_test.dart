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
import 'package:twogether_app/shared/widgets/app_chip.dart';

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

  Future<ShoppingList> pumpDetail(WidgetTester tester) async {
    late ShoppingList list;
    await tester.runAsync(() async {
      final ListsRepository repo = getIt<ListsRepository>();
      final ShoppingList old = await repo.createList(
        name: 'Old trips',
        type: ListType.simple,
      );
      for (final String t in ['Mlijeko', 'Mlijeko', 'Čokolada', 'Kruh']) {
        await repo.addItem(old.id, t);
      }
      list = await repo.createList(name: 'Groceries', type: ListType.simple);
      await repo.addItem(list.id, 'Kruh');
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
    return list;
  }

  Finder chip(String label) =>
      find.widgetWithText(AppChip, label, skipOffstage: false);

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('empty field shows "Often added", skipping unchecked items', (
    tester,
  ) async {
    await pumpDetail(tester);

    expect(find.text('Often added'), findsOneWidget);
    expect(chip('Mlijeko'), findsOneWidget);
    expect(chip('Čokolada'), findsOneWidget);
    // "Kruh" is already unchecked in this list.
    expect(chip('Kruh'), findsNothing);
    // Most frequent first.
    expect(
      tester.getTopLeft(chip('Mlijeko')).dx,
      lessThan(tester.getTopLeft(chip('Čokolada')).dx),
    );

    await disposeTree(tester);
  });

  testWidgets('typing filters chips, ignoring diacritics', (tester) async {
    await pumpDetail(tester);

    await tester.enterText(find.byType(TextField), 'cokol');
    await tester.pumpAndSettle();
    expect(find.text('Often added'), findsNothing);
    expect(chip('Čokolada'), findsOneWidget);
    expect(chip('Mlijeko'), findsNothing);

    await tester.enterText(find.byType(TextField), 'mlij');
    await tester.pumpAndSettle();
    expect(chip('Mlijeko'), findsOneWidget);
    expect(chip('Čokolada'), findsNothing);

    await tester.enterText(find.byType(TextField), 'qqq');
    await tester.pumpAndSettle();
    expect(find.byType(AppChip), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('tapping a chip adds the item, keeps focus and haptics', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);
    final ShoppingList list = await pumpDetail(tester);

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'mlij');
    await tester.pumpAndSettle();
    haptics.clear();
    await tester.tap(chip('Mlijeko'));
    await tester.pumpAndSettle();

    expect(haptics, ['HapticFeedbackType.selectionClick']);
    expect(find.text('Mlijeko'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isTrue,
    );
    // Now unchecked in the list, so no longer suggested.
    expect(chip('Mlijeko'), findsNothing);

    late List<ListItem> items;
    await tester.runAsync(() async {
      items = await getIt<ListsRepository>().watchItems(list.id).first;
    });
    expect(items.map((ListItem i) => i.text), contains('Mlijeko'));

    await disposeTree(tester);
  });
}
