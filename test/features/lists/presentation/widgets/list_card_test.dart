import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart' show ListType;
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/presentation/widgets/list_card.dart';
import 'package:twogether_app/shared/widgets/app_card.dart';
import 'package:twogether_app/shared/widgets/app_list_tile_icon.dart';

import '../../../../shared/widgets/theme_harness.dart';

ShoppingList _list(ListType type) => ShoppingList(
  id: 'l1',
  name: 'Kitchen renovation',
  type: type,
  position: 0,
  createdBy: 'u1',
  updatedAt: DateTime(2026, 11, 16),
  openCount: 4,
  totalCount: 6,
);

void main() {
  testBothThemes('surface card, accent-soft tile, heading name, no badge', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int taps = 0;
    final AppColorTokens c = await pumpThemed(
      tester,
      ListCard(
        list: _list(ListType.complex),
        currency: 'EUR',
        onTap: () => taps++,
      ),
      brightness: brightness,
    );

    final DecoratedBox card = tester.widget(
      find
          .descendant(
            of: find.byType(AppCard),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final BoxDecoration d = card.decoration as BoxDecoration;
    expect(d.color, c.surface);
    expect(d.borderRadius, BorderRadius.circular(AppRadius.radiusMd));

    final Container tile = tester.widget(
      find
          .descendant(
            of: find.byType(AppListTileIcon),
            matching: find.byType(Container),
          )
          .first,
    );
    expect((tile.decoration! as BoxDecoration).color, c.accentSoft);
    expect(tester.getSize(find.byType(AppListTileIcon)), const Size(40, 40));
    expect(tester.widget<Text>(find.text('KR')).style!.color, c.accentText);

    final Text name = tester.widget(find.text('Kitchen renovation'));
    expect(name.style!.fontSize, 18);
    expect(name.style!.fontWeight, FontWeight.w700);
    expect(find.text('Complex'), findsNothing);

    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.byType(ListCard)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.98,
    );
    await g.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('shows the compact budget bar only when a budget is set', (
    WidgetTester tester,
  ) async {
    await pumpThemed(
      tester,
      ListCard(list: _list(ListType.complex), currency: 'EUR'),
      brightness: Brightness.light,
    );
    expect(find.byKey(const Key('listCardBudgetBar')), findsNothing);

    await pumpThemed(
      tester,
      ListCard(
        list: _list(ListType.complex).copyWith(
          budgetMinor: 300000,
          plannedTotal: 210000,
          spentTotal: 124000,
        ),
        currency: 'EUR',
      ),
      brightness: Brightness.light,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('listCardBudgetBar')), findsOneWidget);
    expect(find.text('€1.240,00 of €3.000,00'), findsOneWidget);
  });
}
