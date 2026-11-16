import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_bottom_sheet.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('sheet: surface, radius-xl, shadow, grabber, title, scrim', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () => AppBottomSheet.show<void>(
            context,
            title: 'Add',
            child: const Text('Expense'),
          ),
          child: const Text('open'),
        ),
      ),
      brightness: brightness,
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(AppMotion.durationSlow ~/ 3);
    // Mid-rise the sheet is still below its resting place.
    final double midTop = tester
        .getTopLeft(find.byKey(const Key('appSheetSurface')))
        .dy;
    await tester.pumpAndSettle();
    final double restTop = tester
        .getTopLeft(find.byKey(const Key('appSheetSurface')))
        .dy;
    expect(midTop, greaterThan(restTop));

    final DecoratedBox surface = tester.widget(
      find.byKey(const Key('appSheetSurface')),
    );
    final BoxDecoration d = surface.decoration as BoxDecoration;
    expect(d.color, c.surface);
    expect(
      d.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(AppRadius.radiusXl)),
    );
    expect(d.boxShadow, c.shadowSheet);

    expect(
      tester.getSize(find.byKey(const Key('appSheetGrabber'))),
      const Size(36, 5),
    );
    final Container grabber = tester.widget(
      find.byKey(const Key('appSheetGrabber')),
    );
    expect((grabber.decoration! as BoxDecoration).color, c.line);
    expect(tester.widget<Text>(find.text('Add')).style!.fontSize, 24);

    final ModalBarrier barrier = tester.widget(find.byType(ModalBarrier).last);
    expect(barrier.color, c.scrim);

    // Tapping the scrim dismisses the sheet.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsNothing);
  });
}
