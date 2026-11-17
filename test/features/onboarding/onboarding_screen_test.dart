import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/onboarding/presentation/screens/onboarding_screen.dart';

import '../../support/haptics_recorder.dart';

const String _shopping = 'Start a shopping list';
const String _expense = 'Log a shared expense';
const String _event = 'Add a date to remember';

Widget _app(Widget home, {bool reduceMotion = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduceMotion),
  child: MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  OnboardingChoice? result;
  bool popped = false;

  Future<void> open(WidgetTester tester) async {
    result = null;
    popped = false;
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<OnboardingChoice>(
                  MaterialPageRoute<OnboardingChoice>(
                    builder: (_) => const OnboardingScreen(),
                  ),
                );
                popped = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('shows the title, three cards and a skip button', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text("Let's set up your space"), findsOneWidget);
    expect(find.text(_shopping), findsOneWidget);
    expect(find.text(_expense), findsOneWidget);
    expect(find.text(_event), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
  });

  for (final (String label, OnboardingChoice choice) in [
    (_shopping, OnboardingChoice.shoppingList),
    (_expense, OnboardingChoice.expense),
    (_event, OnboardingChoice.event),
  ]) {
    testWidgets('the "$label" card pops its choice with a tap haptic', (
      tester,
    ) async {
      final List<String> haptics = recordHaptics(tester);
      await open(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(popped, isTrue);
      expect(result, choice);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });
  }

  testWidgets('"Skip for now" pops with no choice', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    expect(popped, isTrue);
    expect(result, isNull);
  });

  testWidgets('cards stagger in: the first leads, the last follows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const OnboardingScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final double first = _opacityOf(tester, _shopping);
    final double last = _opacityOf(tester, _event);
    expect(first, greaterThan(last));
    expect(last, lessThan(1.0));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, _event), 1.0);
  });

  testWidgets('with reduced motion every card is fully visible at once', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const OnboardingScreen(), reduceMotion: true));
    await tester.pump();
    for (final String text in [_shopping, _expense, _event]) {
      expect(_opacityOf(tester, text), 1.0);
    }
  });
}
