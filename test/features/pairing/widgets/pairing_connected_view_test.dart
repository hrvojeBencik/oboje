import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/pairing/presentation/widgets/pairing_connected_view.dart';

import '../../../support/haptics_recorder.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required String partnerName,
    bool reduceMotion = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PairingConnectedView(partnerName: partnerName),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the partner first name and fires one success haptic', (
    tester,
  ) async {
    final List<String> haptics = recordHaptics(tester);

    await pump(tester, partnerName: 'Ana');
    await tester.pumpAndSettle();

    expect(find.text("You're connected with Ana"), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(haptics, hasLength(1));
  });

  testWidgets(
    'with reduced motion the check is full size at once, same text and one '
    'haptic',
    (tester) async {
      final List<String> haptics = recordHaptics(tester);

      await pump(tester, partnerName: 'Ana', reduceMotion: true);
      await tester.pump();

      expect(find.text("You're connected with Ana"), findsOneWidget);
      final Transform scale = tester.widget<Transform>(
        find.ancestor(
          of: find.byIcon(Icons.check_rounded),
          matching: find.byType(Transform),
        ),
      );
      expect(scale.transform.storage[0], 1.0);
      expect(haptics, hasLength(1));
    },
  );

  testWidgets('falls back to a name-free sentence when the name is unknown', (
    tester,
  ) async {
    recordHaptics(tester);

    await pump(tester, partnerName: '');
    await tester.pumpAndSettle();

    expect(find.text("You're connected"), findsOneWidget);
  });
}
