import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/month_summary.dart';
import 'package:oboje_app/features/home/domain/home_data.dart';
import 'package:oboje_app/features/home/domain/partner_activity.dart';
import 'package:oboje_app/features/home/presentation/widgets/home_activity_section.dart';

void main() {
  testWidgets('check-off rows read "Ana ticked ..." single and grouped', (
    tester,
  ) async {
    final HomeData data = HomeData(
      partnerName: 'Ana Horvat',
      partnerInitial: 'A',
      myName: 'Test',
      myInitial: 'T',
      activeLists: const [],
      monthSpend: MonthSummary(
        month: DateTime(2026, 9),
        spend: 0,
        income: 0,
        expenseCount: 0,
      ),
      upcoming: const [],
      currency: 'EUR',
      activity: [
        PartnerActivity(
          kind: PartnerActivityKind.itemsChecked,
          targetId: 'l1',
          at: DateTime(2026, 9, 1, 10),
          listName: 'Groceries',
          itemText: 'Milk',
        ),
        PartnerActivity(
          kind: PartnerActivityKind.itemsChecked,
          targetId: 'l2',
          at: DateTime(2026, 9, 1, 9),
          count: 3,
          listName: 'Hardware',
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
    expect(find.text('Ana ticked Milk in Groceries'), findsOneWidget);
    expect(find.text('Ana ticked 3 items in Hardware'), findsOneWidget);
  });

  testWidgets('activity rows name the partner by first name only', (
    tester,
  ) async {
    final HomeData data = HomeData(
      partnerName: 'Hrvoje Bencik',
      partnerInitial: 'H',
      myName: 'Test',
      myInitial: 'T',
      activeLists: const [],
      monthSpend: MonthSummary(
        month: DateTime(2026, 9),
        spend: 0,
        income: 0,
        expenseCount: 0,
      ),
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
