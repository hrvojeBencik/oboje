import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/theme/app_color_tokens.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/monthly_budget.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_prefill.dart';
import 'package:oboje_app/features/finance/presentation/bloc/monthly_budget_state.dart';
import 'package:oboje_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:oboje_app/features/finance/presentation/widgets/monthly_budget_card.dart';
import 'package:oboje_app/features/finance/presentation/widgets/monthly_budget_sheet.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/shared/widgets/app_progress_bar.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) => MaterialApp(
    theme: theme ?? AppTheme.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );

  group('MonthlyBudgetCardView', () {
    testWidgets('empty state shows calm prompt and triggers onTap', (
      tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrap(
          MonthlyBudgetCardView(
            state: const MonthlyBudgetState.empty(),
            currency: 'EUR',
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text("This month's budget"), findsOneWidget);
      expect(find.text('Set a monthly limit'), findsOneWidget);

      await tester.tap(find.byKey(const Key('monthlyBudgetEmptyCard')));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('normal state (<80%) shows spent/limit, left, accent bar, '
        'days left and daily hint', (tester) async {
      await tester.pumpWidget(
        wrap(
          MonthlyBudgetCardView(
            state: MonthlyBudgetState.active(
              MonthlyBudget(
                month: DateTime(2026, 3),
                limit: 100000,
                spent: 40000,
                daysLeft: 12,
              ),
            ),
            currency: 'EUR',
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('€400,00'), findsOneWidget);
      expect(find.text('of €1.000,00'), findsOneWidget);
      expect(find.text('€600,00 left'), findsOneWidget);
      expect(find.text('12 days left · ≈ €50,00 a day'), findsOneWidget);

      final AppProgressBar bar = tester.widget<AppProgressBar>(
        find.byKey(const Key('monthlyBudgetBar')),
      );
      expect(bar.value, closeTo(0.4, 1e-6));
      expect(bar.color, AppColorTokens.dark.accent);
    });

    testWidgets('warning state (>=80%) switches progress bar to warning color '
        'in both dark and light themes', (tester) async {
      for (final (ThemeData theme, Color expected) in [
        (AppTheme.dark, AppColorTokens.dark.warning),
        (AppTheme.light, AppColorTokens.light.warning),
      ]) {
        await tester.pumpWidget(
          wrap(
            MonthlyBudgetCardView(
              state: MonthlyBudgetState.active(
                MonthlyBudget(
                  month: DateTime(2026, 3),
                  limit: 100000,
                  spent: 85000,
                  daysLeft: 5,
                ),
              ),
              currency: 'EUR',
              onTap: () {},
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        final AppProgressBar bar = tester.widget<AppProgressBar>(
          find.byKey(const Key('monthlyBudgetBar')),
        );
        expect(bar.color, expected);
        expect(find.text('€150,00 left'), findsOneWidget);
        expect(find.text('5 days left · ≈ €30,00 a day'), findsOneWidget);
      }
    });

    testWidgets('over-limit state shows negative color, "€X over", and omits '
        'daily hint', (tester) async {
      await tester.pumpWidget(
        wrap(
          MonthlyBudgetCardView(
            state: MonthlyBudgetState.active(
              MonthlyBudget(
                month: DateTime(2026, 3),
                limit: 100000,
                spent: 112550,
                daysLeft: 1,
              ),
            ),
            currency: 'EUR',
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final AppProgressBar bar = tester.widget<AppProgressBar>(
        find.byKey(const Key('monthlyBudgetBar')),
      );
      expect(bar.value, 1.0);
      expect(bar.color, AppColorTokens.dark.negative);
      expect(find.text('€125,50 over'), findsOneWidget);
      expect(find.text('1 day left'), findsOneWidget);
      expect(find.textContaining('a day'), findsNothing);
    });
  });

  group('MonthlyBudgetSheet & AddTransactionSheet live preview', () {
    late FakePartnershipRepository partnerships;

    setUp(() async {
      await configureDependencies(env: Environment.test);
      partnerships =
          getIt<PartnershipRepository>() as FakePartnershipRepository;
      partnerships.setCurrent(
        Partnership(
          id: 'p1',
          user1Id: 'u1',
          user2Id: 'u2',
          inviteCode: 'ABC123',
          inviteExpiresAt: DateTime.utc(2026, 12, 31),
          status: PartnershipStatus.active,
          currency: 'EUR',
        ),
      );
      getIt<CurrentPartnership>().set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    });

    tearDown(() async {
      await getIt.reset();
    });

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }

    void usePhoneSurface(WidgetTester tester) {
      tester.view.physicalSize = const Size(393, 852) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    testWidgets('MonthlyBudgetSheet sets and removes the limit, and surfaces '
        'offline error inline', (tester) async {
      usePhoneSurface(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showMonthlyBudgetSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      // Open sheet with no limit: Remove limit is hidden.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('monthlyBudgetRemoveButton')), findsNothing);

      // Type 500 and simulate offline failure first.
      partnerships.failWith = 'offline';
      await tester.tap(find.text('5'));
      await tester.tap(find.text('0'));
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('monthlyBudgetSaveButton')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('monthlyBudgetError')), findsOneWidget);
      expect(find.textContaining('offline'), findsOneWidget);

      // Clear failure and save.
      partnerships.failWith = null;
      await tester.tap(find.byKey(const Key('monthlyBudgetSaveButton')));
      await tester.pumpAndSettle();
      expect(getIt<CurrentPartnership>().monthlyBudgetCents, 50000);

      // Reopen sheet: Remove limit is now shown and clears the limit.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('monthlyBudgetRemoveButton')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('monthlyBudgetRemoveButton')));
      await tester.pumpAndSettle();
      expect(getIt<CurrentPartnership>().monthlyBudgetCents, isNull);

      await disposeTree(tester);
    });

    testWidgets('AddTransactionSheet shows live budget preview and does not '
        'double count when editing an existing expense', (tester) async {
      usePhoneSurface(tester);
      getIt<CurrentPartnership>().updateMonthlyBudgetCents(10000); // €100

      final FinanceRepository finance = getIt<FinanceRepository>();
      late Transaction existing;
      await tester.runAsync(() async {
        final Category cat = await finance.addCategory(
          name: 'Groceries',
          icon: '🛒',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        );
        existing = await finance.addTransaction(
          amount: 4000, // €40 already spent this month
          type: TransactionType.expense,
          categoryId: cat.id,
          paidBy: Payer.user1,
          occurredOn: DateTime.now(),
        );
      });

      AddTransactionPrefill? currentPrefill;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: ElevatedButton(
                onPressed: () =>
                    showAddTransactionSheet(context, prefill: currentPrefill),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      // 1. New expense: €60 left this month -> type €50 -> €10 left after this
      //    -> type 0 (making €500) -> €440 over the limit.
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('€60,00 left this month'), findsOneWidget);

      await tester.tap(find.text('5'));
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('€10,00 left after this'), findsOneWidget);

      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();
      expect(find.text('€440,00 over the limit'), findsOneWidget);

      // Switching to Income hides the preview.
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('addTransactionBudgetPreview')),
        findsNothing,
      );

      // Close sheet (confirm discard since amount was typed).
      await tester.tap(find.byKey(const Key('closeTransactionButton')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();

      // 2. Editing existing €40 expense: must NOT double count (still €60 left
      //    after this, NOT €20!).
      currentPrefill = AddTransactionPrefill.existing(existing);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('€60,00 left after this'), findsOneWidget);

      await tester.tap(find.byKey(const Key('closeTransactionButton')));
      await tester.pumpAndSettle();
      await disposeTree(tester);
    });
  });
}
