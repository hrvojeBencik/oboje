import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/shared/widgets/app_tab_bar.dart';

void main() {
  testWidgets('renders four labels; taps route to onTap and onFabPressed', (
    WidgetTester tester,
  ) async {
    int? tappedIndex;
    bool fabPressed = false;
    const List<AppTabItem> items = <AppTabItem>[
      AppTabItem(icon: Icons.home_outlined, label: 'Home'),
      AppTabItem(icon: Icons.checklist_rounded, label: 'Lists'),
      AppTabItem(icon: Icons.account_balance_wallet_outlined, label: 'Finance'),
      AppTabItem(icon: Icons.calendar_today_outlined, label: 'Calendar'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: AppTabBar(
            currentIndex: 0,
            onTap: (int index) => tappedIndex = index,
            onFabPressed: () => fabPressed = true,
            items: items,
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Lists'), findsOneWidget);
    expect(find.text('Finance'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);

    await tester.tap(find.text('Finance'));
    await tester.pump();
    expect(tappedIndex, 2);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(fabPressed, isTrue);
  });
}
