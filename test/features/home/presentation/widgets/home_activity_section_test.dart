import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/balance.dart';
import 'package:twogether_app/features/home/domain/home_data.dart';
import 'package:twogether_app/features/home/domain/partner_activity.dart';
import 'package:twogether_app/features/home/presentation/widgets/home_activity_section.dart';

void main() {
  testWidgets('activity rows name the partner by first name only', (
    tester,
  ) async {
    final HomeData data = HomeData(
      partnerName: 'Hrvoje Bencik',
      partnerInitial: 'H',
      myName: 'Test',
      myInitial: 'T',
      activeLists: const [],
      balance: RunningBalance.zero,
      upcoming: const [],
      currency: 'EUR',
      activity: [
        PartnerActivity(
          kind: PartnerActivityKind.expenseLogged,
          targetId: 't1',
          at: DateTime(2026, 9, 1, 10),
          amount: 500000,
          categoryName: 'Gifts',
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: HomeActivitySection(data: data, now: DateTime(2026, 9, 1, 11)),
        ),
      ),
    );

    expect(find.textContaining('Hrvoje logged'), findsOneWidget);
    expect(find.textContaining('Bencik'), findsNothing);
    expect(find.textContaining('Gifts'), findsOneWidget);
  });
}
