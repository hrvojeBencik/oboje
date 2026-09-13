import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

void main() {
  testWidgets('renders its label and fires onPressed when tapped', (
    WidgetTester tester,
  ) async {
    bool pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppButton(
            label: 'Add expense',
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );

    expect(find.text('Add expense'), findsOneWidget);

    await tester.tap(find.text('Add expense'));
    await tester.pump();

    expect(pressed, isTrue);
  });

  testWidgets('disabled button renders at reduced opacity and does not fire', (
    WidgetTester tester,
  ) async {
    bool pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: AppButton(
            label: 'Disconnect',
            onPressed: null,
            variant: AppButtonVariant.danger,
          ),
        ),
      ),
    );

    final Opacity opacity = tester.widget(find.byType(Opacity));
    expect(opacity.opacity, 0.5);

    await tester.tap(find.text('Disconnect'), warnIfMissed: false);
    await tester.pump();

    expect(pressed, isFalse);
  });

  testWidgets('loading swaps the label for a small progress indicator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: AppButton(label: 'Save', onPressed: null, loading: true),
        ),
      ),
    );

    expect(find.text('Save'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
