import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart' show ListType;
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/presentation/widgets/list_detail_header.dart';

void main() {
  ShoppingList buildList() => ShoppingList(
    id: 'l1',
    name: 'Groceries',
    type: ListType.simple,
    position: 0,
    createdBy: 'u1',
    updatedAt: DateTime.utc(2026, 9, 1),
    openCount: 3,
    totalCount: 5,
  );

  Future<void> pump(WidgetTester tester, String? partnerName) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListDetailHeader(
            list: buildList(),
            currency: 'EUR',
            partnerName: partnerName,
          ),
        ),
      ),
    );
  }

  testWidgets('shows the partner name when known', (tester) async {
    await pump(tester, 'Ana');

    expect(find.textContaining('shared with Ana'), findsOneWidget);
  });

  testWidgets('shows only the first name of a full name', (tester) async {
    await pump(tester, 'Hrvoje Bencik');

    expect(find.textContaining('shared with Hrvoje'), findsOneWidget);
    expect(find.textContaining('Bencik'), findsNothing);
  });

  testWidgets(
    'falls back to "shared with your partner" when the profile is unknown',
    (tester) async {
      await pump(tester, null);

      expect(find.textContaining('shared with your partner'), findsOneWidget);
    },
  );
}
