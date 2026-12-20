import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/receipts/presentation/widgets/warranty_chip.dart';

void main() {
  testWidgets('chip row scrolls so the grown warranty chip is fully visible', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    DateTime? until;
    late StateSetter setOuter;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.of(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, StateSetter set) {
              setOuter = set;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const SizedBox(width: 330),
                    WarrantyChip(
                      expenseDate: DateTime(2026, 12, 11),
                      warrantyUntil: until,
                      onSelected: (_, _) {},
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    setOuter(() => until = DateTime(2028, 12, 11));
    await tester.pumpAndSettle();

    final Rect chip = tester.getRect(find.byKey(const Key('warrantyChip')));
    expect(chip.right, lessThanOrEqualTo(400));
    expect(chip.left, greaterThanOrEqualTo(0));
  });
}
