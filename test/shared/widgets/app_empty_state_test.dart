import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_avatar_pair.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';
import 'package:twogether_app/shared/widgets/app_empty_state.dart';

import 'theme_harness.dart';

void main() {
  testBothThemes('avatar pair, title, muted body and a primary button', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int taps = 0;
    final AppColorTokens c = await pumpThemed(
      tester,
      AppEmptyState(
        title: 'Nothing to buy yet',
        body: 'Add the first thing you both need.',
        actionLabel: 'New list',
        onAction: () => taps++,
        myInitial: 'M',
        partnerInitial: 'L',
      ),
      brightness: brightness,
    );

    final AppAvatarPair pair = tester.widget(find.byType(AppAvatarPair));
    expect(pair.size, 56);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('L'), findsOneWidget);
    expect(find.byType(Icon), findsOneWidget); // only the button's plus
    final Text title = tester.widget(find.text('Nothing to buy yet'));
    expect(title.style!.fontSize, 24);
    expect(
      tester
          .widget<Text>(find.text('Add the first thing you both need.'))
          .style!
          .color,
      c.textMuted,
    );
    final AppButton button = tester.widget(find.byType(AppButton));
    expect(button.variant, AppButtonVariant.primary);
    expect(tester.getSize(find.byType(AppButton)).height, 44);

    await tester.tap(find.text('New list'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
