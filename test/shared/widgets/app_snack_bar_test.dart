import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_snack_bar.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('inverted surface; undo bar drains; confirm has a tick', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      Builder(
        builder: (BuildContext context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const AppSnackBarContent(
                    message: 'Item deleted',
                    drain: Duration(seconds: 8),
                  ),
                  duration: const Duration(seconds: 8),
                  action: SnackBarAction(label: 'Undo', onPressed: () {}),
                ),
              ),
              child: const Text('undo'),
            ),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: AppSnackBarContent(
                      message: 'Expense saved',
                      confirm: true,
                    ),
                  ),
                ),
              child: const Text('confirm'),
            ),
          ],
        ),
      ),
      brightness: brightness,
    );
    final AppColorTokens inverse = AppColorTokens.of(
      brightness == Brightness.dark ? Brightness.light : Brightness.dark,
    );

    await tester.tap(find.text('undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final Material bar = tester.widget(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(bar.color, c.text);
    expect(
      (bar.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(AppRadius.radiusMd),
    );
    expect(
      DefaultTextStyle.of(tester.element(find.text('Item deleted')))
          .style
          .color,
      c.bg,
    );

    double drain() => tester
        .widget<FractionallySizedBox>(find.byKey(const Key('appSnackBarDrain')))
        .widthFactor!;
    final double early = drain();
    await tester.pump(const Duration(seconds: 4));
    expect(drain(), lessThan(early));
    expect(drain(), closeTo(0.46, 0.06));
    final Container fill = tester.widget(
      find.descendant(
        of: find.byKey(const Key('appSnackBarDrain')),
        matching: find.byType(Container),
      ),
    );
    expect(fill.color, inverse.accent);

    await tester.tap(find.text('confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      tester.widget<Icon>(find.byKey(const Key('appSnackBarTick'))).color,
      inverse.positive,
    );
  });
}
