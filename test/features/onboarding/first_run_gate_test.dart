import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/prefs/hint_store.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/usecases/watch_all_events_use_case.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_transactions_use_case.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:twogether_app/features/onboarding/domain/first_run_gate.dart';

class _MockLists extends Mock implements WatchListsUseCase {}

class _MockEvents extends Mock implements WatchAllEventsUseCase {}

class _MockTransactions extends Mock implements WatchTransactionsUseCase {}

class _FakeList extends Fake implements ShoppingList {}

class _FakeEvent extends Fake implements Event {}

class _FakeTransaction extends Fake implements Transaction {}

void main() {
  late MemoryHintStore hints;
  late CurrentPartnership current;
  late _MockLists lists;
  late _MockEvents events;
  late _MockTransactions transactions;

  FirstRunGate build() =>
      FirstRunGate(hints, current, lists, events, transactions);

  void setEmpty() {
    when(() => lists()).thenAnswer((_) => Stream.value(const []));
    when(() => events()).thenAnswer((_) => Stream.value(const []));
    when(() => transactions()).thenAnswer((_) => Stream.value(const []));
  }

  setUp(() {
    hints = MemoryHintStore();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'me',
        partnerId: 'partner',
        currency: 'EUR',
      );
    lists = _MockLists();
    events = _MockEvents();
    transactions = _MockTransactions();
    setEmpty();
  });

  test('shows once for an empty space, then never again', () async {
    expect(await build().shouldShow(), isTrue);
    expect(await build().shouldShow(), isFalse);
    expect(hints.seen, contains(FirstRunGate.keyFor('me')));
  });

  test('a different user on the same device still sees it', () async {
    expect(await build().shouldShow(), isTrue);
    current.set(
      partnershipId: 'p1',
      userId: 'partner',
      partnerId: 'me',
      currency: 'EUR',
    );
    expect(await build().shouldShow(), isTrue);
  });

  test('skipped when the couple already has a list', () async {
    when(() => lists()).thenAnswer((_) => Stream.value([_FakeList()]));
    expect(await build().shouldShow(), isFalse);
    setEmpty();
    expect(await build().shouldShow(), isFalse);
  });

  test('skipped when the couple already has an event', () async {
    when(() => events()).thenAnswer((_) => Stream.value([_FakeEvent()]));
    expect(await build().shouldShow(), isFalse);
  });

  test('skipped when the couple already has an expense', () async {
    when(() => transactions())
        .thenAnswer((_) => Stream.value([_FakeTransaction()]));
    expect(await build().shouldShow(), isFalse);
  });

  test('not shown without a signed-in user', () async {
    current.clear();
    expect(await build().shouldShow(), isFalse);
    expect(hints.seen, isEmpty);
  });
}
