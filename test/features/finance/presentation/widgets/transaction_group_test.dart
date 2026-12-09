import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/transaction_day_group.dart';
import 'package:oboje_app/features/finance/presentation/widgets/transaction_group.dart';

void main() {
  setUp(() {
    getIt.registerSingleton<CurrentPartnership>(
      CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'u1',
          partnerId: 'u2',
          currency: 'EUR',
          user1Id: 'u1',
        ),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'labels yesterday across spring-forward DST (2026-03-30 -> 2026-03-29)',
    (tester) async {
      final DateTime dstDay = DateTime(2026, 3, 29);
      final Transaction tx = Transaction(
        id: 't1',
        amount: 1000,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        occurredOn: dstDay,
        createdBy: 'u1',
        updatedAt: dstDay,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TransactionGroup(
              group: TransactionDayGroup(day: dstDay, transactions: [tx]),
              categoriesById: const {},
              fundsById: const {},
              currency: 'EUR',
              myName: 'Mia',
              partnerName: 'Luka',
              today: DateTime(2026, 3, 30, 0, 30),
              onTap: (_) {},
              onDelete: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('YESTERDAY'), findsOneWidget);
    },
  );
}
