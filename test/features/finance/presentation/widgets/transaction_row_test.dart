import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart'
    show CategoryKind, Payer, TransactionType;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/presentation/widgets/transaction_row.dart';
import 'package:twogether_app/shared/widgets/app_avatar.dart';
import 'package:twogether_app/shared/widgets/app_list_tile_icon.dart';

import '../../../../shared/widgets/theme_harness.dart';

const Category _groceries = Category(
  id: 'c1',
  name: 'Groceries',
  icon: 'cart',
  color: '#000000',
  kind: CategoryKind.expense,
);

Transaction _tx(TransactionType type, Payer paidBy) => Transaction(
  id: 't1',
  amount: 4280,
  type: type,
  categoryId: 'c1',
  paidBy: paidBy,
  occurredOn: DateTime(2026, 11, 16),
  note: 'Konzum',
  createdBy: 'u1',
  updatedAt: DateTime(2026, 11, 16),
);

Widget _row(Transaction t) => SizedBox(
  width: 360,
  child: TransactionRow(
    transaction: t,
    category: _groceries,
    fund: null,
    currency: 'EUR',
    myName: 'Mia',
    partnerName: 'Luka',
    showDivider: false,
  ),
);

BoxDecoration _tile(WidgetTester tester) =>
    tester
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(AppListTileIcon),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  setUp(() {
    if (!getIt.isRegistered<CurrentPartnership>()) {
      getIt.registerSingleton<CurrentPartnership>(CurrentPartnership());
    }
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() => getIt.reset());

  testBothThemes('my expense: accent tile, unsigned bold amount, me avatar', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      _row(_tx(TransactionType.expense, Payer.user1)),
      brightness: brightness,
    );

    expect(_tile(tester).color, c.accentSoft);
    expect(tester.getSize(find.byType(AppListTileIcon)), const Size(40, 40));
    expect(
      tester.getSize(find.byType(TransactionRow)).height,
      greaterThanOrEqualTo(64),
    );
    final TextStyle amount = tabularRootStyle(tester, '€42,80');
    expect(amount.fontWeight, FontWeight.w700);
    expect(amount.color, c.text);
    // Only the digits are tabular; the comma keeps its natural width.
    expect(onlyDigitsTabular(tester, '€42,80'), isTrue);
    final AppAvatar avatar = tester.widget(find.byType(AppAvatar));
    expect(avatar.tone, AppAvatarTone.me);
    expect(avatar.initials, 'M');
    expect(tester.widget<Text>(find.text('Konzum')).style!.fontSize, 17);
  });

  testBothThemes('partner, joint and income change tile, avatar and sign', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final AppColorTokens c = await pumpThemed(
      tester,
      _row(_tx(TransactionType.expense, Payer.user2)),
      brightness: brightness,
    );
    expect(_tile(tester).color, c.partnerSoft);
    expect(
      tester.widget<AppAvatar>(find.byType(AppAvatar)).tone,
      AppAvatarTone.partner,
    );

    await pumpThemed(
      tester,
      _row(_tx(TransactionType.expense, Payer.shared)),
      brightness: brightness,
    );
    expect(_tile(tester).color, c.surfaceAlt);
    expect(find.byType(AppAvatar), findsNothing);

    await pumpThemed(
      tester,
      _row(_tx(TransactionType.income, Payer.user1)),
      brightness: brightness,
    );
    expect(_tile(tester).color, c.positiveSoft);
    expect(tabularRootStyle(tester, '+€42,80').color, c.positive);
  });

  testBothThemes('the caption names the split only when it is not 50/50', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    Future<void> show(Transaction t) =>
        pumpThemed(tester, _row(t), brightness: brightness);

    await show(_tx(TransactionType.expense, Payer.user1));
    expect(find.text('Groceries · paid by Mia'), findsOneWidget);

    await show(
      _tx(TransactionType.expense, Payer.user1).copyWith(user1ShareBps: 6000),
    );
    expect(
      find.text('Groceries · paid by Mia · Split 60 / 40'),
      findsOneWidget,
    );

    await show(
      _tx(TransactionType.expense, Payer.user1).copyWith(user1ShareBps: 10000),
    );
    expect(find.text('Groceries · paid by Mia · Only me'), findsOneWidget);

    await show(
      _tx(TransactionType.expense, Payer.user1).copyWith(user1ShareBps: 0),
    );
    expect(find.text('Groceries · paid by Mia · Only Luka'), findsOneWidget);

    // Joint payments are never split.
    await show(
      _tx(TransactionType.expense, Payer.shared).copyWith(user1ShareBps: 0),
    );
    expect(find.text('Groceries · Shared'), findsOneWidget);
  });

  testBothThemes('a paperclip shows only when the transaction has a receipt', (
    WidgetTester tester,
    Brightness brightness,
  ) async {
    final Transaction t = _tx(TransactionType.expense, Payer.user1);
    await pumpThemed(tester, _row(t), brightness: brightness);
    expect(find.byKey(const Key('transactionReceiptIcon')), findsNothing);

    await pumpThemed(
      tester,
      SizedBox(
        width: 360,
        child: TransactionRow(
          transaction: t,
          category: _groceries,
          fund: null,
          currency: 'EUR',
          myName: 'Mia',
          partnerName: 'Luka',
          showDivider: false,
          hasReceipt: true,
        ),
      ),
      brightness: brightness,
    );
    expect(find.byKey(const Key('transactionReceiptIcon')), findsOneWidget);
    expect(find.byIcon(Icons.attach_file), findsOneWidget);
    expect(
      tester
          .widget<Icon>(find.byKey(const Key('transactionReceiptIcon')))
          .semanticLabel,
      'Has a receipt',
    );
    expect(find.text('Konzum'), findsOneWidget);
  });
}
