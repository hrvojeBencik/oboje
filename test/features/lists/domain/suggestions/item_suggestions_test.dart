import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart' show ListType;
import 'package:twogether_app/features/lists/domain/suggestions/item_suggestions.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 6, 1);
  ItemHistoryEntry e(String text, {int daysAgo = 1}) => ItemHistoryEntry(
    text: text,
    at: now.subtract(Duration(days: daysAgo)),
  );
  List<String> rank(
    List<ItemHistoryEntry> history, {
    List<String> existing = const <String>[],
    String query = '',
    int limit = 5,
  }) => rankItemSuggestions(
    history: history,
    existing: existing,
    now: now,
    query: query,
    limit: limit,
  );

  test('more frequent texts rank first', () {
    expect(
      rank([e('Bread'), e('Milk'), e('Milk'), e('Milk'), e('Eggs'), e('Eggs')]),
      ['Milk', 'Eggs', 'Bread'],
    );
  });

  test('normalizes case and whitespace and groups spellings', () {
    final List<String> r = rank([
      e('milk', daysAgo: 5),
      e('  Milk ', daysAgo: 2),
      e('MILK', daysAgo: 9),
      e('Oat   milk'),
    ]);
    expect(r, ['Milk', 'Oat milk']);
  });

  test('recency breaks a frequency tie and boosts recent items', () {
    expect(rank([e('Old', daysAgo: 150), e('New', daysAgo: 2)]), [
      'New',
      'Old',
    ]);
    expect(rank([e('A', daysAgo: 20), e('A', daysAgo: 30), e('B')]), [
      'A',
      'B',
    ]);
  });

  test('items older than 180 days are ignored', () {
    expect(rank([e('Ancient', daysAgo: 200), e('Fresh')]), ['Fresh']);
  });

  test('items already unchecked in the list are excluded', () {
    expect(rank([e('Milk'), e('Bread')], existing: ['  milk ']), ['Bread']);
  });

  test('typing filters by prefix or contains, prefix first', () {
    final List<ItemHistoryEntry> h = [
      e('Oat milk'),
      e('Oat milk'),
      e('Milk'),
      e('Eggs'),
    ];
    expect(rank(h, query: 'mil'), ['Milk', 'Oat milk']);
    expect(rank(h, query: 'zzz'), isEmpty);
  });

  test('matching ignores diacritics both ways', () {
    final List<ItemHistoryEntry> h = [e('Mlijeko'), e('Čokolada')];
    expect(rank(h, query: 'cokolada'), ['Čokolada']);
    expect(rank(h, query: 'ČOKO'), ['Čokolada']);
    expect(rank([e('Cokolada')], query: 'čoko'), ['Cokolada']);
    expect(rank(h, query: 'mlij'), ['Mlijeko']);
    expect(normalizeItemText(' Žuti  ŠKOLJKA đ '), 'zuti skoljka d');
  });

  test('returns at most the limit, 5 by default', () {
    final List<ItemHistoryEntry> h = [
      for (int i = 0; i < 12; i++) e('Item $i', daysAgo: i + 1),
    ];
    expect(rank(h), hasLength(5));
    expect(rank(h, limit: 3), hasLength(3));
  });

  test('blank texts are skipped', () {
    expect(rank([e('   '), e('')]), isEmpty);
  });

  group('list-aware ranking', () {
    ItemHistoryEntry le(
      String text,
      String listId,
      ListType type, {
      int daysAgo = 1,
    }) => ItemHistoryEntry(
      text: text,
      at: now.subtract(Duration(days: daysAgo)),
      listId: listId,
      listType: type,
    );
    List<String> rankIn(
      List<ItemHistoryEntry> h, {
      String query = '',
      String listId = 'groceries',
      ListType type = ListType.simple,
    }) => rankItemSuggestions(
      history: h,
      existing: const <String>[],
      now: now,
      query: query,
      currentListId: listId,
      currentListType: type,
    );

    final List<ItemHistoryEntry> h = [
      le('Travel adapters', 'trip', ListType.complex),
      le('Travel adapters', 'trip', ListType.complex),
      le('Travel adapters', 'trip', ListType.complex),
      le('Bread', 'weekly', ListType.simple),
      le('Bread', 'weekly', ListType.simple),
      le('Milk', 'groceries', ListType.simple, daysAgo: 60),
    ];

    test('the current list first, then same-type lists; other type out', () {
      expect(rankIn(h), ['Milk', 'Bread']);
    });

    test('typing still matches items from a different type', () {
      expect(rankIn(h, query: 'trav'), ['Travel adapters']);
    });

    test('a complex list sees complex history only when empty', () {
      expect(rankIn(h, listId: 'trip', type: ListType.complex), [
        'Travel adapters',
      ]);
    });

    test('diacritic folding still groups across lists', () {
      expect(
        rankIn([
          le('Čokolada', 'groceries', ListType.simple),
          le('cokolada', 'weekly', ListType.simple),
        ]),
        ['Čokolada'],
      );
    });
  });
}
