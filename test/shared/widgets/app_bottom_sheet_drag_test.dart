import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/shared/widgets/app_bottom_sheet.dart';

import 'theme_harness.dart';

const Key _surface = Key('appSheetSurface');

void main() {
  int keyTaps = 0;
  int guardCalls = 0;

  Future<void> open(
    WidgetTester tester, {
    bool scrollable = false,
    SheetDismissGuard? guard,
    bool disableAnimations = false,
  }) async {
    keyTaps = 0;
    await pumpThemed(
      tester,
      Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () => showAppModalSheet<void>(
            context,
            confirmDismiss: guard,
            builder: (BuildContext c) => SizedBox(
              height: 400,
              child: Column(
                children: [
                  const AppSheetGrabber(),
                  TextButton(
                    key: const Key('numpadKey'),
                    onPressed: () => keyTaps++,
                    child: const Text('7'),
                  ),
                  Expanded(
                    child: scrollable
                        ? ListView(
                            children: [
                              for (int i = 0; i < 30; i++)
                                SizedBox(height: 50, child: Text('row $i')),
                            ],
                          )
                        : const SizedBox.expand(),
                  ),
                ],
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
      brightness: Brightness.light,
      disableAnimations: disableAnimations,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester) => tester.getTopLeft(find.byKey(_surface)).dy;
  Finder sheet() => find.byKey(_surface);
  Finder grabber() => find.byKey(const Key('appSheetGrabber'));

  testWidgets('follows the finger and dismisses past 25% of the height', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final double rest = top(tester);
    final TestGesture g = await tester.startGesture(
      tester.getCenter(grabber()),
    );
    await g.moveBy(const Offset(0, 30));
    await tester.pump();
    final double a = top(tester);
    await g.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(top(tester) - a, closeTo(40, 0.01));
    expect(a, greaterThan(rest));
    await g.moveBy(const Offset(0, 100));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
  });

  testWidgets('springs back below the threshold', (WidgetTester tester) async {
    await open(tester);
    final double rest = top(tester);
    final TestGesture g = await tester.startGesture(
      tester.getCenter(grabber()),
    );
    await g.moveBy(const Offset(0, 50));
    await tester.pump(const Duration(milliseconds: 400));
    await g.up();
    await tester.pumpAndSettle();
    expect(sheet(), findsOneWidget);
    expect(top(tester), closeTo(rest, 0.5));
  });

  testWidgets('scrim fades with the drag', (WidgetTester tester) async {
    await open(tester);
    double alpha() =>
        tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color!.a;
    final double full = alpha();
    final TestGesture g = await tester.startGesture(
      tester.getCenter(grabber()),
    );
    await g.moveBy(const Offset(0, 100));
    await tester.pump();
    expect(alpha(), lessThan(full));
    await g.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a downward fling dismisses', (WidgetTester tester) async {
    await open(tester);
    await tester.fling(grabber(), const Offset(0, 60), 2000);
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
  });

  testWidgets('pulling up resists with a rubber band', (
    WidgetTester tester,
  ) async {
    await open(tester);
    final double rest = top(tester);
    final TestGesture g = await tester.startGesture(
      tester.getCenter(grabber()),
    );
    await g.moveBy(const Offset(0, 40));
    await g.moveBy(const Offset(0, -240));
    await tester.pump();
    final double lift = rest - top(tester);
    expect(lift, greaterThan(0));
    expect(lift, lessThan(100));
    await g.up();
    await tester.pumpAndSettle();
    expect(top(tester), closeTo(rest, 0.5));
  });

  testWidgets('inner scroll at top hands over to the sheet', (
    WidgetTester tester,
  ) async {
    await open(tester, scrollable: true);
    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.text('row 2')),
    );
    await g.moveBy(const Offset(0, 40));
    await g.moveBy(const Offset(0, 150));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
  });

  testWidgets('inner scroll not at top scrolls and the sheet stays', (
    WidgetTester tester,
  ) async {
    await open(tester, scrollable: true);
    final double rest = top(tester);
    await tester.drag(find.text('row 2'), const Offset(0, -200));
    await tester.pumpAndSettle();
    final TestGesture g = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await g.moveBy(const Offset(0, 20));
    await g.moveBy(const Offset(0, 60));
    await tester.pump();
    expect(top(tester), closeTo(rest, 0.01));
    await g.up();
    await tester.pumpAndSettle();
    expect(sheet(), findsOneWidget);
  });

  testWidgets('dirty sheet asks, and stays open when cancelled', (
    WidgetTester tester,
  ) async {
    guardCalls = 0;
    await open(
      tester,
      guard: (BuildContext c) async {
        guardCalls++;
        return false;
      },
    );
    final double rest = top(tester);
    final TestGesture g = await tester.startGesture(
      tester.getCenter(grabber()),
    );
    await g.moveBy(const Offset(0, 40));
    await g.moveBy(const Offset(0, 200));
    await g.up();
    await tester.pumpAndSettle();
    expect(guardCalls, 1);
    expect(sheet(), findsOneWidget);
    expect(top(tester), closeTo(rest, 0.5));
  });

  testWidgets('dirty sheet closes when the guard agrees', (
    WidgetTester tester,
  ) async {
    await open(tester, guard: (BuildContext c) async => true);
    await tester.fling(grabber(), const Offset(0, 60), 2000);
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
  });

  testWidgets('scrim tap asks too', (WidgetTester tester) async {
    guardCalls = 0;
    await open(
      tester,
      guard: (BuildContext c) async {
        guardCalls++;
        return false;
      },
    );
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(guardCalls, 1);
    expect(sheet(), findsOneWidget);
  });

  testWidgets('a tap on a key never dismisses and still fires', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('numpadKey')));
    await tester.pumpAndSettle();
    expect(keyTaps, 1);
    expect(sheet(), findsOneWidget);
  });

  testWidgets('a vertical drag starting on a key may dismiss', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await tester.fling(
      find.byKey(const Key('numpadKey')),
      const Offset(0, 80),
      2000,
    );
    await tester.pumpAndSettle();
    expect(sheet(), findsNothing);
  });

  testWidgets('reduced motion springs back without overshoot', (
    WidgetTester tester,
  ) async {
    await open(tester, disableAnimations: true);
    final double rest = top(tester);
    final TestGesture g = await tester.startGesture(
      tester.getCenter(grabber()),
    );
    await g.moveBy(const Offset(0, 50));
    await tester.pump();
    await g.up();
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(top(tester), greaterThanOrEqualTo(rest - 0.01));
    }
  });
}
