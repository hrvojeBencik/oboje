import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/list_expense_draft.dart';

ListItem _item(String id, {bool checked = true, int? cost}) => ListItem(
  id: id,
  listId: 'l1',
  text: id,
  isChecked: checked,
  position: 0,
  createdBy: 'u1',
  updatedAt: DateTime.utc(2026),
  estimatedCost: cost,
);

void main() {
  test('sums only the ticked items that have a price', () {
    final ListExpenseDraft d = ListExpenseDraft.fromItems([
      _item('a', cost: 250),
      _item('b', cost: 1000),
      _item('c'), // ticked, no price: ignored
      _item('d', checked: false, cost: 9999), // unticked: ignored
    ]);
    expect(d.amountMinor, 1250);
    expect(d.checkedCount, 3);
    expect(d.checkedIds, ['a', 'b', 'c']);
  });

  test('no priced ticked item leaves the amount empty', () {
    final ListExpenseDraft d = ListExpenseDraft.fromItems([
      _item('a'),
      _item('b', checked: false, cost: 500),
    ]);
    expect(d.amountMinor, isNull);
    expect(d.hasChecked, isTrue);
  });

  test('nothing ticked', () {
    final ListExpenseDraft d = ListExpenseDraft.fromItems([
      _item('a', checked: false, cost: 100),
    ]);
    expect(d.hasChecked, isFalse);
    expect(d.amountMinor, isNull);
  });
}
