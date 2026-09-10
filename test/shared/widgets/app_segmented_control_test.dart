import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_segmented_control.dart';

void main() {
  testWidgets('tapping the second segment calls onChanged(1)', (
    WidgetTester tester,
  ) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppSegmentedControl(
            segments: const <String>['Transactions', 'Funds'],
            selectedIndex: 0,
            onChanged: (int index) => selected = index,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Funds'));
    await tester.pump();

    expect(selected, 1);
  });
}
