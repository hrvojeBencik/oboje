import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/shared/widgets/app_week_strip.dart';

import 'theme_harness.dart';

void main() {
  // Monday 16 November 2026.
  final DateTime today = DateTime(2026, 11, 16);
  const Color mine = Colors.red;
  const Color theirs = Colors.blue;

  Key dayKey(int y, int m, int d) => Key('weekStripDay-$y-$m-$d');
  const Key body = Key('weekStripBody');

  Map<DateTime, AppWeekStripDay> info(DateTime first, DateTime last) => {
    DateTime(2026, 11, 17): const AppWeekStripDay(dots: [mine], eventCount: 1),
    DateTime(2026, 11, 18): const AppWeekStripDay(
      dots: [mine, theirs],
      eventCount: 3,
    ),
    DateTime(2026, 11, 24): const AppWeekStripDay(
      dots: [theirs],
      eventCount: 1,
    ),
  };

  Future<void> pump(
    WidgetTester tester, {
    ValueNotifier<bool>? month,
    bool disableAnimations = false,
    List<DateTime>? taps,
    int firstWeekday = DateTime.monday,
  }) async {
    final ValueNotifier<DateTime> selected = ValueNotifier<DateTime>(today);
    final ValueNotifier<bool> mv = month ?? ValueNotifier<bool>(false);
    await pumpThemed(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: mv,
        builder: (BuildContext _, bool isMonth, Widget? _) =>
            ValueListenableBuilder<DateTime>(
              valueListenable: selected,
              builder: (BuildContext _, DateTime day, Widget? _) =>
                  AppWeekStrip(
                    selectedDay: day,
                    today: today,
                    monthView: isMonth,
                    firstWeekday: firstWeekday,
                    dayInfo: info,
                    onDaySelected: (DateTime d) {
                      taps?.add(d);
                      selected.value = d;
                    },
                  ),
            ),
      ),
      brightness: Brightness.light,
      disableAnimations: disableAnimations,
    );
    await tester.pumpAndSettle();
  }

  BoxDecoration decoration(WidgetTester tester, Key key) =>
      tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byKey(key),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;

  double bodyHeight(WidgetTester tester) =>
      tester.getSize(find.byKey(body)).height;

  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.fling(find.byKey(body), Offset(dx, 0), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('week view shows seven days starting Monday, today filled', (
    tester,
  ) async {
    await pump(tester);
    for (int d = 16; d <= 22; d++) {
      expect(find.byKey(dayKey(2026, 11, d)), findsOneWidget);
    }
    expect(find.byKey(dayKey(2026, 11, 15)), findsNothing);
    expect(find.byKey(dayKey(2026, 11, 23)), findsNothing);
    final AppColorTokens c = AppColorTokens.of(Brightness.light);
    expect(decoration(tester, dayKey(2026, 11, 16)).color, c.accent);
    expect(decoration(tester, dayKey(2026, 11, 17)).color, Colors.transparent);
  });

  testWidgets('tapping a day reports it and outlines it', (tester) async {
    final List<DateTime> taps = <DateTime>[];
    await pump(tester, taps: taps);
    expect(decoration(tester, dayKey(2026, 11, 19)).border, isNull);
    await tester.tap(find.byKey(dayKey(2026, 11, 19)));
    await tester.pumpAndSettle();
    expect(taps, [DateTime(2026, 11, 19)]);
    final AppColorTokens c = AppColorTokens.of(Brightness.light);
    final Border border =
        decoration(tester, dayKey(2026, 11, 19)).border! as Border;
    expect(border.top.color, c.accentText);
    expect(border.top.width, 2);
    expect(decoration(tester, dayKey(2026, 11, 16)).border, isNull);
  });

  testWidgets('dots show under days with events', (tester) async {
    await pump(tester);
    int dotsIn(Key k) => find
        .descendant(
          of: find.byKey(k),
          matching: find.byWidgetPredicate(
            (Widget w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).shape == BoxShape.circle,
          ),
        )
        .evaluate()
        .length;
    expect(dotsIn(dayKey(2026, 11, 16)), 0);
    expect(dotsIn(dayKey(2026, 11, 17)), 1);
    expect(dotsIn(dayKey(2026, 11, 18)), 2);
  });

  testWidgets('swiping pages by week', (tester) async {
    await pump(tester);
    await swipe(tester, -300);
    expect(find.byKey(dayKey(2026, 11, 23)), findsOneWidget);
    expect(find.byKey(dayKey(2026, 11, 29)), findsOneWidget);
    expect(find.byKey(dayKey(2026, 11, 22)), findsNothing);
    await swipe(tester, 300);
    await swipe(tester, 300);
    expect(find.byKey(dayKey(2026, 11, 9)), findsOneWidget);
  });

  testWidgets('month toggle grows to six rows with muted neighbours, pages '
      'by month, then collapses', (tester) async {
    final ValueNotifier<bool> month = ValueNotifier<bool>(false);
    await pump(tester, month: month);
    expect(bodyHeight(tester), AppWeekStrip.rowHeight);

    month.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(bodyHeight(tester), greaterThan(AppWeekStrip.rowHeight));
    expect(bodyHeight(tester), lessThan(AppWeekStrip.rowHeight * 6));
    await tester.pumpAndSettle();
    expect(bodyHeight(tester), AppWeekStrip.rowHeight * 6);

    // November 2026's grid runs Mon 26 Oct to Sun 6 Dec.
    expect(find.byKey(dayKey(2026, 10, 26)), findsOneWidget);
    expect(find.byKey(dayKey(2026, 12, 6)), findsOneWidget);
    final AppColorTokens c = AppColorTokens.of(Brightness.light);
    Color textColor(Key k) => tester
        .widget<Text>(
          find.descendant(of: find.byKey(k), matching: find.byType(Text)).first,
        )
        .style!
        .color!;
    expect(textColor(dayKey(2026, 10, 26)).a, lessThan(1));
    expect(textColor(dayKey(2026, 11, 17)), c.text);

    await swipe(tester, -300);
    expect(find.byKey(dayKey(2026, 12, 2)), findsOneWidget);
    expect(find.byKey(dayKey(2027, 1, 10)), findsOneWidget);

    month.value = false;
    await tester.pumpAndSettle();
    expect(bodyHeight(tester), AppWeekStrip.rowHeight);
  });

  testWidgets('reduced motion toggles without animating', (tester) async {
    final ValueNotifier<bool> month = ValueNotifier<bool>(false);
    await pump(tester, month: month, disableAnimations: true);
    month.value = true;
    await tester.pump();
    await tester.pump();
    expect(bodyHeight(tester), AppWeekStrip.rowHeight * 6);
  });

  testWidgets('day cells carry a semantics label with the event count', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pump(tester);
    expect(
      find.bySemanticsLabel('Wednesday 18 November, 3 events'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Monday 16 November, no events'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Tuesday 17 November, 1 event'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the week starts on the given first weekday', (tester) async {
    await pump(tester, firstWeekday: DateTime.sunday);
    expect(find.byKey(dayKey(2026, 11, 15)), findsOneWidget);
    expect(find.byKey(dayKey(2026, 11, 21)), findsOneWidget);
    expect(find.byKey(dayKey(2026, 11, 22)), findsNothing);
  });
}
