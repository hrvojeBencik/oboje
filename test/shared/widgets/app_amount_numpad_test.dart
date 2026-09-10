import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_amount_numpad.dart';

void main() {
  testWidgets('renders 12 keys and emits digit and backspace taps', (
    WidgetTester tester,
  ) async {
    final List<String> emitted = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: AppAmountNumpad(onKey: emitted.add)),
      ),
    );

    expect(find.byType(InkWell), findsNWidgets(12));

    await tester.tap(find.text('7'));
    await tester.pump();
    expect(emitted, contains('7'));

    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(emitted, contains('backspace'));
  });
}
