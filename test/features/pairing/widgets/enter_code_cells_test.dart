import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/pairing/presentation/widgets/enter_code_cells.dart';

import '../../../shared/widgets/theme_harness.dart';

List<BoxDecoration> _cells(WidgetTester tester) => tester
    .widgetList<AnimatedContainer>(
      find.descendant(
        of: find.byKey(const Key('enterCodeCellsRow')),
        matching: find.byType(AnimatedContainer),
      ),
    )
    .map((AnimatedContainer c) => c.decoration! as BoxDecoration)
    .toList();

void main() {
  testBothThemes('six 48x56 surface cells; the next empty one is outlined', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      EnterCodeCells(code: 'K7M', onChanged: (_) {}),
      brightness: brightness,
    );

    final List<BoxDecoration> cells = _cells(tester);
    expect(cells, hasLength(6));
    expect(cells.every((BoxDecoration d) => d.color == c.surface), isTrue);
    expect(cells[3].boxShadow!.single.color, c.accentText);
    expect(cells[2].boxShadow!.single.color.a, 0);
    expect(
      tester
          .getSize(
            find
                .descendant(
                  of: find.byKey(const Key('enterCodeCellsRow')),
                  matching: find.byType(AnimatedContainer),
                )
                .first,
          )
          .width,
      48,
    );
    final Text k = tester.widget(find.text('K'));
    expect(k.style!.fontSize, 24);
    expect(k.style!.color, c.text);
  });

  testBothThemes('a wrong code shakes the row once', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final ValueNotifier<bool> error = ValueNotifier<bool>(false);
    await pumpThemed(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: error,
        builder: (_, bool e, _) =>
            EnterCodeCells(code: 'K7M2QX', onChanged: (_) {}, hasError: e),
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    final double x0 = tester
        .getTopLeft(find.byKey(const Key('enterCodeCellsRow')))
        .dx;

    error.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(
      tester.getTopLeft(find.byKey(const Key('enterCodeCellsRow'))).dx,
      isNot(x0),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const Key('enterCodeCellsRow'))).dx,
      moreOrLessEquals(x0),
    );
  });
}
