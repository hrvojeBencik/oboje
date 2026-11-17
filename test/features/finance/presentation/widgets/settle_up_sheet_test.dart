import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/finance/domain/balance.dart';
import 'package:twogether_app/features/finance/presentation/widgets/settle_up_sheet.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

import '../../../../shared/widgets/theme_harness.dart';

Widget _body(RunningBalance balance, Future<void> Function() onConfirm) =>
    SingleChildScrollView(
      child: SettleUpSheetBody(
        balance: balance,
        myName: 'Mia',
        partnerName: 'Luka',
        currency: 'EUR',
        onConfirm: onConfirm,
      ),
    );

void main() {
  testBothThemes('shows the direction, the breakdown by month and records', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    int recorded = 0;
    await pumpThemed(
      tester,
      _body(
        RunningBalance(
          amount: 8450,
          since: DateTime(2026, 10, 1),
          months: [
            (month: DateTime(2026, 10), amount: 5230),
            (month: DateTime(2026, 11), amount: 3220),
          ],
        ),
        () async => recorded++,
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();

    expect(
      find.text('This records a payment of €84,50 from Luka to Mia.'),
      findsOneWidget,
    );
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('€52,30'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('€32,20'), findsOneWidget);
    expect(find.text('Running balance'), findsOneWidget);
    expect(find.text('Record €84,50 from Luka'), findsOneWidget);

    await tester.tap(find.text('Record €84,50 from Luka'));
    expect(recorded, 1);
  });

  testBothThemes('when the user owes, they record a payment to the partner', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      _body(
        RunningBalance(
          amount: -3100,
          months: [(month: DateTime(2026, 11), amount: -3100)],
        ),
        () async {},
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('This records a payment of €31,00 from Mia to Luka.'),
      findsOneWidget,
    );
    expect(find.text('Record €31,00 to Luka'), findsOneWidget);
  });

  testBothThemes('All square disables the button', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    await pumpThemed(
      tester,
      _body(RunningBalance.zero, () async {}),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
    expect(find.text('All square'), findsOneWidget);
    final AppButton button = tester.widget(find.byType(AppButton));
    expect(button.onPressed, isNull);
  });

  group('settle-up success sequence', () {
    final RunningBalance owed = RunningBalance(
      amount: 8450,
      since: DateTime(2026, 10, 1),
      months: [(month: DateTime(2026, 11), amount: 8450)],
    );
    final Finder success = find.byKey(const Key('settleUpSuccess'));
    final Finder sheetTitle = find.text('Settle up');

    late List<String> haptics;

    setUp(() {
      haptics = <String>[];
    });

    void mockHaptics(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    Future<void> openSheet(
      WidgetTester tester,
      Future<void> Function() onConfirm, {
      bool reduceMotion = false,
    }) async {
      await pumpThemed(
        tester,
        Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () => showSettleUpSheet(
              context,
              balance: owed,
              myName: 'Mia',
              partnerName: 'Luka',
              currency: 'EUR',
              onConfirm: onConfirm,
            ),
            child: const Text('open'),
          ),
        ),
        brightness: Brightness.light,
        disableAnimations: reduceMotion,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(sheetTitle, findsOneWidget);
    }

    String shownAmount(WidgetTester tester) =>
        tester.widget<AppAmountText>(find.byType(AppAmountText)).text;

    testWidgets('rolls to zero, draws the tick, buzzes, then dismisses', (
      WidgetTester tester,
    ) async {
      mockHaptics(tester);
      int writes = 0;
      await openSheet(tester, () async => writes++);
      expect(shownAmount(tester), '€84,50');

      await tester.tap(find.text('Record €84,50 from Luka'));
      // The confirm button is silent: the success haptic is the only one.
      expect(haptics, isEmpty);
      await tester.pump();
      // The write started on the tap, not after any animation.
      expect(writes, 1);
      await tester.pump();
      expect(success, findsOneWidget);
      expect(shownAmount(tester), '€0,00');
      expect(haptics, isEmpty);

      // The two colours have merged and the tick starts: haptic fires.
      await tester.pump(const Duration(milliseconds: 400));
      // `AppHaptics.success` on Android (the test platform) is a medium impact.
      expect(haptics, ['HapticFeedbackType.mediumImpact']);
      expect(sheetTitle, findsOneWidget);

      // Under 900ms in all, the sheet is gone.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(sheetTitle, findsNothing);
      expect(haptics, hasLength(1));
    });

    testWidgets('the write does not wait for the animation', (
      WidgetTester tester,
    ) async {
      mockHaptics(tester);
      final Completer<void> write = Completer<void>();
      int started = 0;
      await openSheet(tester, () {
        started++;
        return write.future;
      });
      await tester.tap(find.text('Record €84,50 from Luka'));
      // AppButton's own press haptic is not the success haptic.
      haptics.clear();
      await tester.pump(const Duration(milliseconds: 500));
      // Still saving: nothing has been celebrated yet.
      expect(started, 1);
      expect(success, findsNothing);
      expect(shownAmount(tester), '€84,50');
      expect(haptics, isEmpty);

      write.complete();
      await tester.pump();
      await tester.pump();
      expect(success, findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('a failed write shows the error and no success animation', (
      WidgetTester tester,
    ) async {
      mockHaptics(tester);
      int attempts = 0;
      await openSheet(tester, () async {
        attempts++;
        throw StateError('disk full');
      });
      await tester.tap(find.text('Record €84,50 from Luka'));
      // AppButton's own press haptic is not the success haptic.
      haptics.clear();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.byKey(const Key('settleUpError')), findsOneWidget);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(success, findsNothing);
      expect(shownAmount(tester), '€84,50');
      expect(haptics, isEmpty);
      // Still open, and the button is back to retry.
      expect(sheetTitle, findsOneWidget);
      final AppButton button = tester.widget(find.byType(AppButton));
      expect(button.onPressed, isNotNull);

      await tester.tap(find.text('Record €84,50 from Luka'));
      // AppButton's own press haptic is not the success haptic.
      haptics.clear();
      await tester.pump();
      expect(attempts, 2);
      await tester.pumpAndSettle();
    });

    testWidgets('reduced motion: settled state at once, no roll, brief hold', (
      WidgetTester tester,
    ) async {
      mockHaptics(tester);
      await openSheet(tester, () async {}, reduceMotion: true);
      await tester.tap(find.text('Record €84,50 from Luka'));
      await tester.pump();
      await tester.pump();
      // A fast cross-fade, with nothing rolling: the amount is already
      // zero and the settled mark is complete before it finishes fading.
      await tester.pump(const Duration(milliseconds: 130));
      expect(success, findsOneWidget);
      expect(shownAmount(tester), '€0,00');
      // One haptic for the whole action: the success one.
      expect(haptics, hasLength(1));
      expect(sheetTitle, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 260));
      await tester.pumpAndSettle();
      expect(sheetTitle, findsNothing);
    });
  });
}
