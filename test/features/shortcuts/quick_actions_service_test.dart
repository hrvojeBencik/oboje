import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/locale_cubit.dart';
import 'package:twogether_app/core/testing/fake_locale_store.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_state.dart';
import 'package:twogether_app/features/shortcuts/data/quick_actions_gateway.dart';
import 'package:twogether_app/features/shortcuts/data/quick_actions_service.dart';
import 'package:twogether_app/features/shortcuts/domain/app_action.dart';
import 'package:twogether_app/features/shortcuts/domain/app_action_dispatcher.dart';

import 'shortcuts_fakes.dart';

class _FakeGateway implements QuickActionsGateway {
  void Function(String type)? onAction;
  List<QuickActionItem>? items;
  int clears = 0;
  int sets = 0;

  @override
  Future<void> initialize(void Function(String type) handler) async {
    onAction = handler;
  }

  @override
  Future<void> setItems(List<QuickActionItem> next) async {
    items = next;
    sets++;
  }

  @override
  Future<void> clear() async {
    items = null;
    clears++;
  }

  List<String> get types => items!.map((QuickActionItem i) => i.type).toList();
}

Future<void> _pump() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _FakeGateway gateway;
  late DispatcherHarness h;
  late LocaleCubit locale;
  late QuickActionsService service;

  setUp(() {
    AppActionDispatcher.sessionTimeout = const Duration(milliseconds: 300);
    gateway = _FakeGateway();
    locale = LocaleCubit(FakeLocaleStore());
  });

  QuickActionsService build(DispatcherHarness harness) {
    h = harness;
    service = QuickActionsService(
      gateway,
      h.dispatcher,
      h.session,
      h.watchLists,
      locale,
    );
    addTearDown(service.dispose);
    addTearDown(locale.close);
    addTearDown(h.session.close);
    return service;
  }

  group('shortcuts', () {
    test('paired with open items: all four, localized', () async {
      build(
        DispatcherHarness(
          session: SessionState.ready(testUser, testPartnership),
          lists: [list('a', 'Groceries')],
        ),
      ).start();
      await _pump();
      expect(gateway.types, [
        QuickActionType.addItem,
        QuickActionType.logExpense,
        QuickActionType.addEvent,
        QuickActionType.startShopping,
      ]);
      expect(gateway.items!.first.title, 'Add to list');
      expect(gateway.items!.map((QuickActionItem i) => i.icon), [
        'shortcut_add_item',
        'shortcut_expense',
        'shortcut_event',
        'shortcut_shopping',
      ]);
    });

    test('start shopping is omitted when nothing is open', () async {
      build(
        DispatcherHarness(
          session: SessionState.ready(testUser, testPartnership),
          lists: [list('a', 'Groceries', open: 0)],
        ),
      ).start();
      await _pump();
      expect(gateway.types, isNot(contains(QuickActionType.startShopping)));
      expect(gateway.items, hasLength(3));
    });

    test('titles follow the app language', () async {
      await locale.select(const Locale('hr'));
      build(
        DispatcherHarness(
          session: SessionState.ready(testUser, testPartnership),
        ),
      ).start();
      await _pump();
      expect(gateway.items!.first.title, 'Dodaj na popis');
      await locale.select(const Locale('en'));
      await _pump();
      expect(gateway.items!.first.title, 'Add to list');
    });

    test('removed when signed out, set again after sign-in', () async {
      build(
        DispatcherHarness(
          session: SessionState.ready(testUser, testPartnership),
        ),
      ).start();
      await _pump();
      expect(gateway.items, isNotNull);
      h.session.set(const SessionState.signedOut());
      await _pump();
      expect(gateway.items, isNull);
      h.ready();
      await _pump();
      expect(gateway.items, isNotNull);
    });

    test('a signed-out launch clears stale shortcuts once', () async {
      build(DispatcherHarness(session: const SessionState.signedOut())).start();
      await _pump();
      expect(gateway.clears, 1);
    });

    test('loading leaves the shortcuts alone', () async {
      build(DispatcherHarness()).start();
      await _pump();
      expect(gateway.clears, 0);
      expect(gateway.sets, 0);
    });

    test('identical lists are not pushed to the platform twice', () async {
      build(
        DispatcherHarness(
          session: SessionState.ready(testUser, testPartnership),
        ),
      ).start();
      await _pump();
      h.ready();
      await _pump();
      expect(gateway.sets, 1);
    });
  });

  group('taps', () {
    final Map<String, String> expected = <String, String>{
      QuickActionType.addItem: 'addItemSheet',
      QuickActionType.logExpense: 'expenseSheet',
      QuickActionType.addEvent: 'eventSheet',
      QuickActionType.startShopping: 'shopping:a',
    };

    for (final MapEntry<String, String> e in expected.entries) {
      test('warm start ${e.key}', () async {
        build(
          DispatcherHarness(
            session: SessionState.ready(testUser, testPartnership),
            lists: [list('a', 'Groceries')],
          ),
        ).start();
        gateway.onAction!(e.key);
        await _pump();
        expect(h.ui.calls, [e.value]);
      });

      test('cold start ${e.key} waits for the session', () async {
        build(DispatcherHarness(lists: [list('a', 'Groceries')])).start();
        // The plugin delivers the launch action right after initialize,
        // while the session is still loading.
        gateway.onAction!(e.key);
        await _pump();
        expect(h.ui.calls, isEmpty);
        h.ready();
        await _pump();
        expect(h.ui.calls, [e.value]);
      });

      test('signed out ${e.key} is ignored', () async {
        build(
          DispatcherHarness(
            session: const SessionState.signedOut(),
            lists: [list('a', 'Groceries')],
          ),
        ).start();
        gateway.onAction!(e.key);
        await _pump();
        expect(h.ui.calls, isEmpty);
      });
    }

    test('unknown types are ignored', () async {
      build(
        DispatcherHarness(
          session: SessionState.ready(testUser, testPartnership),
        ),
      ).start();
      gateway.onAction!('something.else');
      await _pump();
      expect(h.ui.calls, isEmpty);
    });
  });
}
