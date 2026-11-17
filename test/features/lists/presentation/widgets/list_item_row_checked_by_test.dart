import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/presentation/widgets/list_item_row.dart';

void main() {
  setUp(() {
    getIt.registerSingleton<CurrentPartnership>(
      CurrentPartnership()..set(
        partnershipId: 'p1',
        userId: 'me',
        partnerId: 'ana',
        currency: 'EUR',
      ),
    );
  });
  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester, ListItem item) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ListItemRow(
          item: item,
          listType: ListType.simple,
          currency: 'EUR',
          myName: 'Me',
          partnerName: 'Ana',
          onToggle: (_) {},
          onOpenDetail: (_) {},
        ),
      ),
    ),
  );

  ListItem item({required bool checked, String? by}) => ListItem(
    id: 'i',
    listId: 'l',
    text: 'Milk',
    isChecked: checked,
    checkedBy: by,
    position: 0,
    createdBy: 'me',
    updatedAt: DateTime.utc(2026),
  );

  testWidgets('shows "by Ana" for an item the partner ticked', (tester) async {
    await pump(tester, item(checked: true, by: 'ana'));
    expect(find.text('by Ana'), findsOneWidget);
  });

  testWidgets('no caption for my own tick, unchecked or unknown', (
    tester,
  ) async {
    await pump(tester, item(checked: true, by: 'me'));
    expect(find.text('by Ana'), findsNothing);
    await pump(tester, item(checked: false));
    expect(find.text('by Ana'), findsNothing);
    await pump(tester, item(checked: true));
    expect(find.text('by Ana'), findsNothing);
  });
}
