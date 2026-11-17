import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_tab_bar.dart';

import '../../support/haptics_recorder.dart';
import 'theme_harness.dart';

const List<AppTabItem> _items = <AppTabItem>[
  AppTabItem(icon: Icons.home_outlined, label: 'Home'),
  AppTabItem(icon: Icons.checklist_rounded, label: 'Lists'),
  AppTabItem(icon: Icons.account_balance_wallet_outlined, label: 'Money'),
  AppTabItem(icon: Icons.calendar_today_outlined, label: 'Calendar'),
];

Widget _bar({
  int index = 0,
  ValueChanged<int>? onTap,
  VoidCallback? onFab,
  bool open = false,
}) => AppTabBar(
  currentIndex: index,
  onTap: onTap ?? (_) {},
  onFabPressed: onFab ?? () {},
  items: _items,
  fabOpen: open,
);

void main() {
  testWidgets('renders four labels; taps route to onTap and onFabPressed', (
    WidgetTester tester,
  ) async {
    int? tappedIndex;
    bool fabPressed = false;
    await pumpThemed(
      tester,
      _bar(
        onTap: (int index) => tappedIndex = index,
        onFab: () => fabPressed = true,
      ),
      brightness: Brightness.light,
    );

    for (final AppTabItem item in _items) {
      expect(find.text(item.label), findsOneWidget);
    }
    await tester.tap(find.text('Money'));
    await tester.pump();
    expect(tappedIndex, 2);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(fabPressed, isTrue);
  });

  testBothThemes('pill bar 64 high on surface; active tab accent-text', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      _bar(index: 1),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    final Container pill = tester.widget(
      find.byKey(const Key('appTabBarPill')),
    );
    final BoxDecoration d = pill.decoration! as BoxDecoration;
    expect(d.color, c.surface);
    expect(d.borderRadius, BorderRadius.circular(AppRadius.radiusPill));
    expect(d.border, Border.all(color: c.line));
    expect(tester.getSize(find.byKey(const Key('appTabBarPill'))).height, 64);

    Color? labelColor(String s) =>
        DefaultTextStyle.of(tester.element(find.text(s))).style.color;
    expect(labelColor('Lists'), c.accentText);
    expect(labelColor('Home'), c.textMuted);

    final Container fab = tester.widget(find.byKey(const Key('appTabBarFab')));
    final BoxDecoration f = fab.decoration! as BoxDecoration;
    expect(f.color, c.accent);
    expect(f.boxShadow, c.shadowFloat);
    expect(
      tester.getSize(find.byKey(const Key('appTabBarFab'))),
      const Size(56, 56),
    );
    // The plus sits to the right of the pill.
    expect(
      tester.getCenter(find.byKey(const Key('appTabBarFab'))).dx,
      greaterThan(
        tester.getTopRight(find.byKey(const Key('appTabBarPill'))).dx,
      ),
    );
  });

  testBothThemes('the plus turns 45 degrees while its sheet is open', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(tester, _bar(), brightness: brightness);
    expect(
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
      0,
    );
    await pumpThemed(tester, _bar(open: true), brightness: brightness);
    expect(
      tester.widget<AnimatedRotation>(find.byType(AnimatedRotation)).turns,
      0.125,
    );
  });

  testWidgets('switching tabs gives one selection tick, the same tab none, '
      'the FAB one light tap', (WidgetTester tester) async {
    final List<String> haptics = recordHaptics(tester);
    await pumpThemed(tester, _bar(), brightness: Brightness.light);

    await tester.tap(find.text('Money'));
    await tester.pump();
    expect(haptics, <String>['HapticFeedbackType.selectionClick']);

    haptics.clear();
    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(haptics, isEmpty);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(haptics, <String>['HapticFeedbackType.lightImpact']);
  });
}
