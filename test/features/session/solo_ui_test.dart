import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart'
    show CategoryKind, ListType, Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/session/solo_scope.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/month_summary.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/presentation/widgets/transaction_row.dart';
import 'package:oboje_app/features/home/domain/home_data.dart';
import 'package:oboje_app/features/home/presentation/widgets/home_invite_card.dart';
import 'package:oboje_app/features/home/presentation/widgets/home_partner_strip.dart';
import 'package:oboje_app/features/home/presentation/widgets/home_spend_hero.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/presentation/widgets/assignee_picker_row.dart';
import 'package:oboje_app/features/lists/presentation/widgets/list_detail_header.dart';
import 'package:oboje_app/shared/widgets/app_avatar.dart';
import 'package:oboje_app/shared/widgets/app_avatar_pair.dart';
import 'package:oboje_app/shared/widgets/app_chip.dart';
import 'package:oboje_app/shared/widgets/app_empty_state.dart';

/// Everything that names, shows or asks for a partner steps aside while the
/// user is on their own, and comes back when the partner joins.
void main() {
  late CurrentPartnership current;

  void space({String? partnerId}) => current.set(
    partnershipId: 'p1',
    userId: 'u1',
    partnerId: partnerId,
    currency: 'EUR',
    user1Id: 'u1',
  );

  setUp(() {
    current = CurrentPartnership();
    getIt.registerSingleton<CurrentPartnership>(current);
  });

  tearDown(() async => getIt.reset());

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SoloScope(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SoloScope', () {
    testWidgets('follows the partner joining, without a restart', (
      tester,
    ) async {
      space();
      await pump(
        tester,
        Builder(
          builder: (BuildContext context) =>
              Text(context.isSolo ? 'solo' : 'paired'),
        ),
      );
      expect(find.text('solo'), findsOneWidget);

      space(partnerId: 'u2');
      await tester.pumpAndSettle();

      expect(find.text('paired'), findsOneWidget);
    });

    testWidgets('without a scope it reads the current value', (tester) async {
      space();
      late bool solo;
      await tester.pumpWidget(
        Builder(
          builder: (BuildContext context) {
            solo = context.isSolo;
            return const SizedBox.shrink();
          },
        ),
      );
      expect(solo, isTrue);
    });
  });

  group('Home', () {
    final HomeData data = HomeData(
      partnerName: '',
      partnerInitial: '?',
      myName: 'Mia',
      myInitial: 'M',
      activeLists: const <ShoppingList>[],
      monthSpend: MonthSummary(
        month: DateTime(2026, 11),
        spend: 1000,
        income: 0,
        expenseCount: 1,
      ),
      upcoming: const [],
      currency: 'EUR',
    );

    testWidgets('on their own the header is just the user, never "null" or a '
        'former partner', (tester) async {
      space();
      await pump(tester, HomePartnerStrip(data: data));

      expect(find.text('Mia'), findsOneWidget);
      expect(find.textContaining('&'), findsNothing);
      expect(find.text('Former partner'), findsNothing);
      expect(find.textContaining('null'), findsNothing);
      expect(find.byType(AppAvatarPair), findsNothing);
      expect(find.byType(AppAvatar), findsOneWidget);
    });

    testWidgets('with a partner the header shows both', (tester) async {
      space(partnerId: 'u2');
      await pump(
        tester,
        HomePartnerStrip(
          data: data.copyWith(partnerName: 'Luka', partnerInitial: 'L'),
        ),
      );

      expect(find.text('Mia & Luka'), findsOneWidget);
      expect(find.byType(AppAvatarPair), findsOneWidget);
    });

    testWidgets('the month hero says "Spent", not "Spent together"', (
      tester,
    ) async {
      space();
      await pump(
        tester,
        HomeSpendHero(summary: data.monthSpend, currency: 'EUR'),
      );
      expect(find.text('Spent in November'), findsOneWidget);
      expect(find.textContaining('together'), findsNothing);

      space(partnerId: 'u2');
      await tester.pumpAndSettle();
      expect(find.text('Spent together in November'), findsOneWidget);
    });

    group('invite card', () {
      testWidgets('is dismissed for good: a new card stays hidden', (
        tester,
      ) async {
        final MemoryHintStore store = MemoryHintStore();
        space();
        await pump(tester, HomeInviteCard(hintStore: store, userId: 'u1'));
        expect(find.byKey(const Key('homeInviteCard')), findsOneWidget);
        expect(find.text('Better together'), findsOneWidget);

        await tester.tap(find.byKey(const Key('homeInviteDismiss')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('homeInviteCard')), findsNothing);
        expect(await store.isClaimed(HomeInviteCard.keyFor('u1')), isTrue);

        await pump(tester, HomeInviteCard(hintStore: store, userId: 'u1'));
        expect(find.byKey(const Key('homeInviteCard')), findsNothing);
      });

      testWidgets('another user on the same phone still sees it', (
        tester,
      ) async {
        final MemoryHintStore store = MemoryHintStore()
          ..seen.add(HomeInviteCard.keyFor('u1'));
        space();
        await pump(tester, HomeInviteCard(hintStore: store, userId: 'u9'));
        expect(find.byKey(const Key('homeInviteCard')), findsOneWidget);
      });
    });
  });

  group('Money', () {
    const Category groceries = Category(
      id: 'c1',
      name: 'Groceries',
      icon: 'cart',
      color: '#000000',
      kind: CategoryKind.expense,
    );
    final Transaction expense = Transaction(
      id: 't1',
      amount: 4280,
      type: TransactionType.expense,
      categoryId: 'c1',
      paidBy: Payer.user1,
      occurredOn: DateTime(2026, 11, 16),
      createdBy: 'u1',
      updatedAt: DateTime(2026, 11, 16),
    );
    Widget row() => TransactionRow(
      transaction: expense,
      category: groceries,
      fund: null,
      currency: 'EUR',
      myName: 'Mia',
      partnerName: null,
      showDivider: false,
    );

    testWidgets('a transaction row names no payer and shows no avatar', (
      tester,
    ) async {
      space();
      await pump(tester, row());

      expect(find.text('Groceries'), findsWidgets);
      expect(find.textContaining('paid by'), findsNothing);
      expect(find.textContaining('Mia'), findsNothing);
      expect(find.byType(AppAvatar), findsNothing);
    });

    testWidgets('with a partner it still says who paid', (tester) async {
      space(partnerId: 'u2');
      await pump(tester, row());

      expect(find.textContaining('paid by'), findsOneWidget);
      expect(find.byType(AppAvatar), findsOneWidget);
    });
  });

  group('Lists', () {
    final ShoppingList list = ShoppingList(
      id: 'l1',
      name: 'Groceries',
      type: ListType.simple,
      position: 0,
      createdBy: 'u1',
      openCount: 2,
      totalCount: 3,
      updatedAt: DateTime(2026, 11, 16),
    );

    testWidgets('the list header does not say it is shared', (tester) async {
      space();
      await pump(
        tester,
        ListDetailHeader(list: list, currency: 'EUR', partnerName: null),
      );

      expect(find.textContaining('shared with'), findsNothing);
      expect(find.text('2 left'), findsOneWidget);
    });

    testWidgets('with a partner the list header says who it is shared with', (
      tester,
    ) async {
      space(partnerId: 'u2');
      await pump(
        tester,
        ListDetailHeader(list: list, currency: 'EUR', partnerName: 'Luka'),
      );

      expect(find.textContaining('shared with Luka'), findsOneWidget);
    });

    testWidgets('assigning offers only the user and nobody', (tester) async {
      space();
      await pump(
        tester,
        AssigneePickerRow(assignedTo: null, myName: 'Mia', onChanged: (_) {}),
      );

      final List<String> labels = tester
          .widgetList<AppChip>(find.byType(AppChip))
          .map((AppChip c) => c.label)
          .toList();
      expect(labels, <String>['Mia', 'Nobody']);
    });
  });

  group('empty states', () {
    testWidgets('show only the user', (tester) async {
      space();
      await pump(
        tester,
        const AppEmptyState(title: 'Nothing', body: 'Add one', myInitial: 'M'),
      );

      expect(find.byType(AppAvatarPair), findsNothing);
      expect(find.byType(AppAvatar), findsOneWidget);
    });

    testWidgets('show the pair once the partner is there', (tester) async {
      space(partnerId: 'u2');
      await pump(
        tester,
        const AppEmptyState(
          title: 'Nothing',
          body: 'Add one',
          myInitial: 'M',
          partnerInitial: 'L',
        ),
      );

      expect(find.byType(AppAvatarPair), findsOneWidget);
    });
  });
}
