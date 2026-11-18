import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/push/presentation/widgets/push_primer.dart';

/// The primer's content; when it may appear at all (once, paired, never at
/// startup) is covered in push_coordinator_test.dart.
void main() {
  Future<bool?> openPrimer(WidgetTester tester, {Locale? locale}) async {
    bool? result;
    bool done = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (_) => const Scaffold(body: PushPrimerBody()),
                  ),
                );
                done = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(done, isFalse);
    return result;
  }

  testWidgets('offers Turn on and Not now, in English', (tester) async {
    await openPrimer(tester);
    expect(find.text('Turn on'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });

  testWidgets('and in Croatian', (tester) async {
    await openPrimer(tester, locale: const Locale('hr'));
    expect(find.text('Uključi'), findsOneWidget);
    expect(find.text('Ne sada'), findsOneWidget);
  });

  testWidgets('Turn on closes the sheet with true', (tester) async {
    await openPrimer(tester);
    await tester.tap(find.byKey(const Key('pushPrimerAccept')));
    await tester.pumpAndSettle();
    expect(find.text('Turn on'), findsNothing);
  });

  testWidgets('Not now closes the sheet', (tester) async {
    await openPrimer(tester);
    await tester.tap(find.byKey(const Key('pushPrimerDecline')));
    await tester.pumpAndSettle();
    expect(find.text('Not now'), findsNothing);
  });
}
