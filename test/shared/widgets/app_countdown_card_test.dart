import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:oboje_app/shared/widgets/app_countdown_card.dart';

void main() {
  Future<String> pumpCount(
    WidgetTester tester, {
    required DateTime now,
    required DateTime target,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AppCountdownCard(
            title: 'Trip to Rome',
            target: target,
            now: now,
            subtitle: 'Subtitle',
          ),
        ),
      ),
    );
    await tester.pump();
    return tester.widget<AppAmountText>(find.byType(AppAmountText)).text;
  }

  testWidgets(
    'counts calendar days, not 24-hour blocks: event 2 days away at 10:00 '
    'seen at 15:00 shows "2 d", not "Tomorrow"',
    (tester) async {
      final String count = await pumpCount(
        tester,
        now: DateTime(2026, 12, 9, 15, 0),
        target: DateTime(2026, 12, 11, 10, 0),
      );

      expect(count, '2 d');
    },
  );

  testWidgets(
    'event tomorrow morning seen late tonight shows "Tomorrow", not "Today"',
    (tester) async {
      final String count = await pumpCount(
        tester,
        now: DateTime(2026, 12, 9, 23, 30),
        target: DateTime(2026, 12, 10, 9, 0),
      );

      expect(count, 'Tomorrow');
    },
  );

  testWidgets('event today later in the evening shows "Today"', (tester) async {
    final String count = await pumpCount(
      tester,
      now: DateTime(2026, 12, 9, 1, 0),
      target: DateTime(2026, 12, 9, 23, 0),
    );

    expect(count, 'Today');
  });

  testWidgets('spring-forward DST (2026-03-29): 2 calendar days shows "2 d"', (
    tester,
  ) async {
    final String count = await pumpCount(
      tester,
      now: DateTime(2026, 3, 28, 15, 0),
      target: DateTime(2026, 3, 30, 10, 0),
    );

    expect(count, '2 d');
  });

  testWidgets(
    'spring-forward DST (2026-03-29): tomorrow morning shows "Tomorrow"',
    (tester) async {
      final String count = await pumpCount(
        tester,
        now: DateTime(2026, 3, 28, 15, 0),
        target: DateTime(2026, 3, 29, 10, 0),
      );

      expect(count, 'Tomorrow');
    },
  );

  testWidgets('fall-back DST (2026-10-25): 2 calendar days shows "2 d"', (
    tester,
  ) async {
    final String count = await pumpCount(
      tester,
      now: DateTime(2026, 10, 24, 15, 0),
      target: DateTime(2026, 10, 26, 10, 0),
    );

    expect(count, '2 d');
  });

  testWidgets(
    'UTC target is evaluated on its local calendar day',
    (tester) async {
      // Pick a local instant 2 calendar days after `now` at 00:30 local time,
      // then pass it in UTC (for UTC+ zones like Europe/Belgrade, its UTC date
      // is the previous day).
      final DateTime now = DateTime(2026, 3, 20, 22, 0);
      final DateTime targetUtc = DateTime(2026, 3, 22, 0, 30).toUtc();

      final String count = await pumpCount(
        tester,
        now: now,
        target: targetUtc,
      );

      expect(count, '2 d');
    },
  );
}
