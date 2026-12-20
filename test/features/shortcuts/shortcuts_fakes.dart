import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart'
    show ListType, PartnershipStatus;
import 'package:oboje_app/core/session/last_used_list.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/usecases/add_item_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action_dispatcher.dart';
import 'package:oboje_app/features/shortcuts/domain/app_action_ui.dart';

const AuthUser testUser = AuthUser(id: 'u1', email: 'a@b.test');

final Partnership testPartnership = Partnership(
  id: 'p1',
  user1Id: 'u1',
  user2Id: 'u2',
  inviteCode: 'K7M2QX',
  inviteExpiresAt: DateTime.utc(2026, 9, 12),
  status: PartnershipStatus.active,
  currency: 'EUR',
);

/// A [SessionCubit] whose state the test sets directly.
class FakeSessionCubit extends Cubit<SessionState> implements SessionCubit {
  FakeSessionCubit(super.initial);

  void set(SessionState state) => emit(state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ShoppingList list(
  String id,
  String name, {
  int open = 1,
  DateTime? updatedAt,
}) => ShoppingList(
  id: id,
  name: name,
  type: ListType.simple,
  position: 0,
  createdBy: 'u1',
  updatedAt: updatedAt ?? DateTime.utc(2026, 1, 1),
  openCount: open,
  totalCount: open,
);

class _MockWatchLists extends Mock implements WatchListsUseCase {}

class _MockAddItem extends Mock implements AddItemUseCase {}

/// Records what [AppActionUi] was asked to do.
class RecordingUi implements AppActionUi {
  final List<String> calls = <String>[];

  @override
  Future<void> waitUntilReady() async {}

  @override
  void showAddItemSheet() => calls.add('addItemSheet');

  @override
  void showExpenseSheet() => calls.add('expenseSheet');

  @override
  void showEventSheet() => calls.add('eventSheet');

  @override
  void openShopping(String listId) => calls.add('shopping:$listId');

  @override
  void openListsTab() => calls.add('listsTab');

  @override
  void openList(String listId) => calls.add('list:$listId');

  @override
  void openHomeTab() => calls.add('homeTab');

  @override
  void openFinanceTab() => calls.add('financeTab');

  @override
  void openCalendarTab() => calls.add('calendarTab');

  @override
  void openEvent(String eventId) => calls.add('event:$eventId');

  @override
  void openWeeklyCheckin() => calls.add('checkin');

  @override
  void openReceipts({String? transactionId}) =>
      calls.add(transactionId == null ? 'receipts' : 'receipts:$transactionId');

  @override
  void toastItemAdded({required String item, required String list}) =>
      calls.add('toast:$item:$list');
}

/// A dispatcher wired to fakes, with the added items recorded in [added]
/// as `listId:text`.
class DispatcherHarness {
  DispatcherHarness({
    SessionState? session,
    List<ShoppingList> lists = const <ShoppingList>[],
  }) : session = FakeSessionCubit(session ?? const SessionState.loading()) {
    final _MockWatchLists watch = _MockWatchLists();
    when(() => watch.call()).thenAnswer((_) => Stream.value(lists));
    final _MockAddItem add = _MockAddItem();
    when(() => add.call(any(), any())).thenAnswer((Invocation i) async {
      final String listId = i.positionalArguments[0] as String;
      final String text = i.positionalArguments[1] as String;
      added.add('$listId:$text');
      return ListItem(
        id: 'i${added.length}',
        listId: listId,
        text: text,
        isChecked: false,
        position: 0,
        createdBy: 'u1',
        updatedAt: DateTime.utc(2026, 1, 1),
      );
    });
    watchLists = watch;
    dispatcher = AppActionDispatcher(this.session, watch, add, lastUsed, ui);
  }

  final FakeSessionCubit session;
  final RecordingUi ui = RecordingUi();
  final LastUsedList lastUsed = LastUsedList();
  final List<String> added = <String>[];
  late final WatchListsUseCase watchLists;
  late final AppActionDispatcher dispatcher;

  void ready() => session.set(SessionState.ready(testUser, testPartnership));
}
