import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/presentation/widgets/list_items_section.dart';

ListItem _item(String id, int position) => ListItem(
  id: id,
  listId: 'l',
  text: 'Item $id',
  isChecked: false,
  position: position,
  createdBy: 'u1',
  updatedAt: DateTime.utc(2026),
);

TextStyle _rowTextStyle(WidgetTester tester, Finder within) => tester
    .widget<AnimatedDefaultTextStyle>(
      find
          .descendant(
            of: within,
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    )
    .style;

void main() {
  testWidgets('the lifted row keeps its text style', (
    WidgetTester tester,
  ) async {
    final List<(int, int)> reorders = <(int, int)>[];
    final List<ListItem> items = [_item('a', 0), _item('b', 1), _item('c', 2)];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ListItemsSection(
                items: items,
                listType: ListType.simple,
                currency: 'EUR',
                myName: null,
                partnerName: null,
                hasDone: false,
                onToggle: (_) {},
                onDeleteItem: (_) {},
                onReorder: (int o, int n) => reorders.add((o, n)),
                onOpenDetail: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    final Finder rowA = find.ancestor(
      of: find.text('Item a'),
      matching: find.byType(Dismissible),
    );
    final TextStyle before = tester
        .widget<AnimatedDefaultTextStyle>(
          find
              .descendant(
                of: rowA,
                matching: find.byType(AnimatedDefaultTextStyle),
              )
              .first,
        )
        .style;
    final TextStyle ambient = DefaultTextStyle.of(
      tester.element(find.text('Item a')),
    ).style;

    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.text('Item a')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, 40));
    await g.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 100));

    final Finder proxy = find.byKey(const Key('reorderProxy'));
    expect(proxy, findsOneWidget);
    final Finder lifted = find.descendant(
      of: proxy,
      matching: find.text('Item a'),
    );
    expect(lifted, findsOneWidget);
    expect(DefaultTextStyle.of(tester.element(lifted)).style, ambient);
    expect(_rowTextStyle(tester, proxy), before);

    await g.up();
    await tester.pumpAndSettle();
    expect(reorders, isNotEmpty);
  });
}
