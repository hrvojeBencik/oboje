import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action.dart';
import 'package:oboje_app/features/shortcuts/domain/deep_link_parser.dart';

AppAction? _p(String url) => DeepLinkParser.parse(Uri.parse(url));

void main() {
  group('DeepLinkParser', () {
    test('add-item with text and list', () {
      expect(
        _p('oboje://add-item?text=Milk&list=l1'),
        const AddItemAction(text: 'Milk', listId: 'l1'),
      );
    });

    test('add-item decodes spaces, plus and percent escapes', () {
      expect(
        _p('oboje://add-item?text=Oat%20milk%202%2B1'),
        const AddItemAction(text: 'Oat milk 2+1'),
      );
    });

    test('add-item without text opens quick add', () {
      expect(_p('oboje://add-item'), const AddItemAction());
      expect(_p('oboje://add-item?text=%20'), const AddItemAction());
    });

    test('expense, event and shopping', () {
      expect(_p('oboje://expense'), const LogExpenseAction());
      expect(_p('oboje://event'), const AddEventAction());
      expect(_p('oboje://checkin'), const OpenCheckinAction());
      expect(_p('oboje://shopping'), const StartShoppingAction());
      expect(
        _p('oboje://shopping?list=l9'),
        const StartShoppingAction(listId: 'l9'),
      );
    });

    test('accepts the triple-slash form', () {
      expect(_p('oboje:///expense'), const LogExpenseAction());
    });

    test('leaves the auth callback alone', () {
      expect(_p('oboje://login-callback/'), isNull);
      expect(_p('oboje://login-callback/?code=abc'), isNull);
      expect(_p('oboje://login-callback#access_token=x&type=signup'), isNull);
    });

    test('parses the push notification links', () {
      expect(_p('oboje://list?id=L1'), const OpenListAction('L1'));
      expect(_p('oboje://list'), isNull);
      expect(_p('oboje://expenses'), const OpenFinanceAction());
      expect(_p('oboje://settle'), const OpenFinanceAction());
      expect(_p('oboje://home'), const OpenHomeAction());
      expect(_p('oboje://calendar'), const OpenCalendarAction());
      expect(
        _p('oboje://calendar?event=E1'),
        const OpenCalendarAction(eventId: 'E1'),
      );
      expect(_p('oboje://receipts'), const OpenReceiptsAction());
      expect(
        _p('oboje://receipts?transaction=T1'),
        const OpenReceiptsAction(transactionId: 'T1'),
      );
      expect(
        _p('oboje://receipts?transaction=T1&from=warranty'),
        const OpenReceiptsAction(transactionId: 'T1'),
      );
    });

    test('ignores other schemes and unknown actions', () {
      expect(_p('https://add-item?text=Milk'), isNull);
      expect(_p('oboje://nope'), isNull);
      expect(_p('oboje://'), isNull);
    });
  });

  group('QuickActionType', () {
    test('maps every type and rejects unknown ones', () {
      expect(
        QuickActionType.toAction(QuickActionType.addItem),
        const AddItemAction(),
      );
      expect(
        QuickActionType.toAction(QuickActionType.logExpense),
        const LogExpenseAction(),
      );
      expect(
        QuickActionType.toAction(QuickActionType.addEvent),
        const AddEventAction(),
      );
      expect(
        QuickActionType.toAction(QuickActionType.startShopping),
        const StartShoppingAction(),
      );
      expect(QuickActionType.toAction('other'), isNull);
    });
  });
}
