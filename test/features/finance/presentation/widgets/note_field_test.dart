import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/presentation/widgets/note_field.dart';

/// The recurring-expense form shows the note field from the start; it used
/// to take focus and pop the keyboard over the form as soon as it opened.
void main() {
  Future<void> pump(WidgetTester tester, Widget field) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: field),
    ),
  );

  bool hasFocus(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

  testWidgets('does not take focus on its own', (tester) async {
    await pump(tester, NoteField(initialValue: '', onChanged: (_) {}));
    await tester.pumpAndSettle();
    expect(hasFocus(tester), isFalse);
  });

  testWidgets('takes focus when asked to', (tester) async {
    await pump(
      tester,
      NoteField(initialValue: '', onChanged: (_) {}, autofocus: true),
    );
    await tester.pumpAndSettle();
    expect(hasFocus(tester), isTrue);
  });
}
