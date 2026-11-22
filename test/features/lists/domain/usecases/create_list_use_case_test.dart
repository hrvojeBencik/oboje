import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/events/app_event_bus.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/lists/data/repositories/drift_lists_repository.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/usecases/create_list_use_case.dart';

void main() {
  test('a list created from a template gets its items, in order', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    final CurrentPartnership current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    final DriftListsRepository repository = DriftListsRepository(
      db,
      current,
      FixedClock(DateTime.utc(2026, 11, 22)),
      AppEventBus(),
    );

    final ShoppingList list = await CreateListUseCase(repository)(
      name: 'Trip packing',
      type: ListType.simple,
      items: const ['Passports', 'Chargers', 'Sunglasses'],
    );

    final List<ListItem> items = await repository.watchItems(list.id).first;
    expect(items.map((ListItem i) => i.text), [
      'Passports',
      'Chargers',
      'Sunglasses',
    ]);
  });

  test('the new list never shows up empty: it appears with its items in '
      'one go', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    final CurrentPartnership current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    final DriftListsRepository repository = DriftListsRepository(
      db,
      current,
      FixedClock(DateTime.utc(2026, 11, 22)),
      AppEventBus(),
    );
    final List<int> seenCounts = <int>[];
    final sub = repository.watchLists().listen((List<ShoppingList> lists) {
      for (final ShoppingList l in lists) {
        seenCounts.add(l.totalCount);
      }
    });
    addTearDown(sub.cancel);

    await CreateListUseCase(repository)(
      name: 'Trip packing',
      type: ListType.simple,
      items: const ['Passports', 'Chargers', 'Sunglasses'],
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(seenCounts, isNotEmpty);
    expect(seenCounts.every((int c) => c == 3), isTrue, reason: '$seenCounts');
  });
}
