import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';
import 'package:twogether_app/shared/widgets/app_confirm_dialog.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('card, safe secondary first, danger confirm returns true', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    bool? result;
    final AppColorTokens c = await pumpThemed(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () async => result = await showAppConfirmDialog(
            context,
            title: 'Delete your account?',
            body: 'Your sign-in and profile are removed for good.',
            cancelLabel: 'Cancel',
            confirmLabel: 'Delete account',
          ),
          child: const Text('open'),
        ),
      ),
      brightness: brightness,
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final DecoratedBox card = tester.widget(
      find.byKey(const Key('appConfirmDialogCard')),
    );
    final BoxDecoration d = card.decoration as BoxDecoration;
    expect(d.color, c.surface);
    expect(d.borderRadius, BorderRadius.circular(AppRadius.radiusLg));
    expect(d.boxShadow, c.shadowSheet);
    expect(
      tester.widget<Text>(find.text('Delete your account?')).style!.fontSize,
      18,
    );

    final List<AppButton> buttons = tester
        .widgetList<AppButton>(find.byType(AppButton))
        .toList();
    expect(buttons.first.variant, AppButtonVariant.secondary);
    expect(buttons.last.variant, AppButtonVariant.danger);
    // Listed first (the test font's square glyphs make the labels too
    // wide to share a row here, so only the order is checked).
    expect(buttons.first.label, 'Cancel');
    final ModalBarrier barrier = tester.widget(find.byType(ModalBarrier).last);
    expect(barrier.color, c.scrim);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(result, isTrue);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });
}
