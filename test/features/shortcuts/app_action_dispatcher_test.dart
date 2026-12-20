import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart' show PartnershipStatus;
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action_dispatcher.dart';

import 'shortcuts_fakes.dart';

void main() {
  late DispatcherHarness h;

  setUp(() {
    AppActionDispatcher.sessionTimeout = const Duration(milliseconds: 200);
  });

  DispatcherHarness ready({List<ShoppingList> lists = const []}) {
    h = DispatcherHarness(lists: lists)..ready();
    return h;
  }

  group('session gating', () {
    test('signed out: ignored', () async {
      h = DispatcherHarness(session: const SessionState.signedOut());
      expect(await h.dispatcher.dispatch(const LogExpenseAction()), isFalse);
      expect(h.ui.calls, isEmpty);
    });

    test('signed in but still setting up the space: ignored', () async {
      h = DispatcherHarness(session: const SessionState.settingUp(testUser));
      expect(await h.dispatcher.dispatch(const AddEventAction()), isFalse);
      expect(h.ui.calls, isEmpty);
    });

    test('a solo user is in their space: the action runs', () async {
      h = DispatcherHarness(
        session: SessionState.ready(
          testUser,
          testPartnership.copyWith(
            status: PartnershipStatus.pending,
            user2Id: null,
          ),
        ),
      );
      expect(await h.dispatcher.dispatch(const LogExpenseAction()), isTrue);
      expect(h.ui.calls, ['expenseSheet']);
    });

    test('cold start: waits for the session, then acts', () async {
      h = DispatcherHarness();
      final Future<bool> result = h.dispatcher.dispatch(
        const LogExpenseAction(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(h.ui.calls, isEmpty);
      h.ready();
      expect(await result, isTrue);
      expect(h.ui.calls, ['expenseSheet']);
    });

    test('cold start that ends signed out is ignored', () async {
      h = DispatcherHarness();
      final Future<bool> result = h.dispatcher.dispatch(
        const LogExpenseAction(),
      );
      h.session.set(const SessionState.signedOut());
      expect(await result, isFalse);
      expect(h.ui.calls, isEmpty);
    });

    test('a session that never settles gives up', () async {
      h = DispatcherHarness();
      expect(await h.dispatcher.dispatch(const AddEventAction()), isFalse);
      expect(h.ui.calls, isEmpty);
    });
  });

  group('warm start', () {
    test('expense and event open their sheets', () async {
      ready();
      await h.dispatcher.dispatch(const LogExpenseAction());
      await h.dispatcher.dispatch(const AddEventAction());
      expect(h.ui.calls, ['expenseSheet', 'eventSheet']);
    });

    test('add to list without text opens quick add', () async {
      ready(lists: [list('a', 'Groceries')]);
      await h.dispatcher.dispatch(const AddItemAction());
      expect(h.ui.calls, ['addItemSheet']);
    });

    test('add to list with no lists goes to the lists tab', () async {
      ready();
      await h.dispatcher.dispatch(const AddItemAction());
      expect(h.ui.calls, ['listsTab']);
    });

    test('start shopping uses the most recent list with open items', () async {
      ready(
        lists: [
          list('old', 'Old', updatedAt: DateTime.utc(2026, 1, 1)),
          list('new', 'New', updatedAt: DateTime.utc(2026, 3, 1)),
          list('done', 'Done', open: 0, updatedAt: DateTime.utc(2026, 5, 1)),
        ],
      );
      await h.dispatcher.dispatch(const StartShoppingAction());
      expect(h.ui.calls, ['shopping:new']);
    });

    test('push links open the list, the tabs and the event', () async {
      ready(lists: [list('a', 'A')]);
      await h.dispatcher.dispatch(const OpenListAction('a'));
      await h.dispatcher.dispatch(const OpenHomeAction());
      await h.dispatcher.dispatch(const OpenFinanceAction());
      await h.dispatcher.dispatch(const OpenCalendarAction());
      await h.dispatcher.dispatch(const OpenCalendarAction(eventId: 'E1'));
      await h.dispatcher.dispatch(const OpenReceiptsAction());
      await h.dispatcher.dispatch(
        const OpenReceiptsAction(transactionId: 'T1'),
      );
      expect(h.ui.calls, [
        'list:a',
        'homeTab',
        'financeTab',
        'calendarTab',
        'event:E1',
        'receipts',
        'receipts:T1',
      ]);
    });

    test(
      'open check-in opens the weekly check-in and tracks checkin.opened',
      () async {
        final List<AnalyticsRecord> records = <AnalyticsRecord>[];
        Analytics.debugRecorder = records.add;
        addTearDown(() => Analytics.debugRecorder = null);

        ready();
        await h.dispatcher.dispatch(const OpenCheckinAction());
        expect(h.ui.calls, ['checkin']);
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.checkinOpened,
              )
              .props,
          <String, Object?>{'source': 'notification'},
        );
      },
    );

    test('start shopping prefers the last used list', () async {
      ready(lists: [list('a', 'A'), list('b', 'B')]);
      h.lastUsed.set('a');
      await h.dispatcher.dispatch(const StartShoppingAction());
      expect(h.ui.calls, ['shopping:a']);
    });

    test('start shopping with nothing open falls back to lists', () async {
      ready(lists: [list('a', 'A', open: 0)]);
      await h.dispatcher.dispatch(const StartShoppingAction());
      expect(h.ui.calls, ['listsTab']);
    });
  });

  group('add-item with text', () {
    test('adds to the given list and toasts', () async {
      ready(lists: [list('a', 'Groceries'), list('b', 'Home')]);
      await h.dispatcher.dispatch(
        const AddItemAction(text: 'Milk', listId: 'b'),
      );
      expect(h.added, ['b:Milk']);
      expect(h.ui.calls, ['toast:Milk:Home']);
      expect(h.lastUsed.listId, 'b');
    });

    test('adds to the last used list when none is given', () async {
      ready(lists: [list('a', 'Groceries'), list('b', 'Home')]);
      h.lastUsed.set('b');
      await h.dispatcher.dispatch(const AddItemAction(text: 'Milk'));
      expect(h.added, ['b:Milk']);
      expect(h.ui.calls, ['toast:Milk:Home']);
    });

    test('falls back to the most recently updated list', () async {
      ready(
        lists: [
          list('a', 'Groceries', updatedAt: DateTime.utc(2026, 1, 1)),
          list('b', 'Home', updatedAt: DateTime.utc(2026, 2, 1)),
        ],
      );
      await h.dispatcher.dispatch(const AddItemAction(text: 'Milk'));
      expect(h.added, ['b:Milk']);
    });

    test('an unknown list id adds nothing and opens quick add', () async {
      ready(lists: [list('a', 'Groceries')]);
      await h.dispatcher.dispatch(
        const AddItemAction(text: 'Milk', listId: 'gone'),
      );
      expect(h.added, isEmpty);
      expect(h.ui.calls, ['addItemSheet']);
    });
  });
}
