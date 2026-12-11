import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/whats_new/domain/entities/whats_new_release.dart';
import 'package:oboje_app/features/whats_new/domain/whats_new_registry.dart';
import 'package:oboje_app/features/whats_new/presentation/widgets/whats_new_entry_row.dart';
import 'package:oboje_app/features/whats_new/presentation/widgets/whats_new_sheet.dart';

void main() {
  final WhatsNewRelease release110 = WhatsNewRegistry.forVersion('1.1.0')!;

  Future<void> pumpHost(
    WidgetTester tester, {
    required ThemeData theme,
    Size size = const Size(390, 844),
    bool disableAnimations = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          disableAnimations: disableAnimations,
        ),
        child: MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      showWhatsNewSheet(context, release: release110),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'displays version title, date badge, all 10 entries and dismisses on Got it',
    (WidgetTester tester) async {
      await pumpHost(tester, theme: AppTheme.dark);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text("What's new in 1.1.0"), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.byType(WhatsNewEntryRow), findsNWidgets(10));
      expect(find.text('Monthly spending limit'), findsOneWidget);
      expect(find.text('Scan receipts'), findsOneWidget);
      expect(find.text('Scan a shopping list'), findsOneWidget);
      expect(find.text('Calendar widgets'), findsOneWidget);
      expect(find.text('Weekly check-in'), findsOneWidget);
      expect(find.text('Thank-yous & monthly recap'), findsOneWidget);
      expect(find.text('Calendar fixes'), findsOneWidget);
      expect(find.byKey(const Key('whatsNewContinue')), findsOneWidget);
      expect(find.text('Got it'), findsOneWidget);

      await tester.tap(find.byKey(const Key('whatsNewContinue')));
      await tester.pumpAndSettle();

      expect(find.text("What's new in 1.1.0"), findsNothing);
    },
  );

  testWidgets(
    'renders cleanly in light theme on a compact screen with Reduce Motion',
    (WidgetTester tester) async {
      await pumpHost(
        tester,
        theme: AppTheme.light,
        size: const Size(375, 667),
        disableAnimations: true,
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text("What's new in 1.1.0"), findsOneWidget);
      expect(find.byKey(const Key('whatsNewContinue')), findsOneWidget);

      // Primary button stays pinned and tappable even on compact screens.
      await tester.tap(find.byKey(const Key('whatsNewContinue')));
      await tester.pumpAndSettle();
      expect(find.text("What's new in 1.1.0"), findsNothing);
    },
  );
}
