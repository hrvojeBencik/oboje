import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart' show CategoryKind;
import 'package:twogether_app/features/finance/domain/category_hint_matcher.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/lists/domain/list_expense_draft.dart';

Category _c(String id, String name) => Category(
  id: id,
  name: name,
  icon: 'cart',
  color: '#FFFFFF',
  kind: CategoryKind.expense,
);

void main() {
  String? match(List<Category> cs) =>
      matchCategoryByHints(cs, kShoppingCategoryHints);

  test('matches English names case-insensitively', () {
    expect(match([_c('1', 'Rent'), _c('2', 'GROCERIES')]), '2');
  });

  test('matches Croatian names', () {
    expect(match([_c('1', 'Stanarina'), _c('2', 'namirnice')]), '2');
    expect(match([_c('1', 'Kupovina')]), '1');
  });

  test('is diacritic-insensitive', () {
    expect(matchCategoryByHints([_c('1', 'Šećer')], ['secer']), '1');
    expect(matchCategoryByHints([_c('1', 'Secer')], ['Šećer']), '1');
  });

  test('exact beats contains, earlier hint beats later', () {
    expect(match([_c('1', 'Groceries & food'), _c('2', 'Groceries')]), '2');
    expect(match([_c('1', 'Shopping'), _c('2', 'Namirnice')]), '2');
  });

  test('falls back to a contains match', () {
    expect(match([_c('1', 'Rent'), _c('2', 'Weekly groceries')]), '2');
  });

  test('returns null when nothing matches', () {
    expect(match([_c('1', 'Rent'), _c('2', 'Fun')]), isNull);
    expect(match(const <Category>[]), isNull);
  });
}
