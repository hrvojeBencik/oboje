import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/lists/domain/budget/list_budget.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';

ListItem _item({int? cost, bool checked = false}) => ListItem(
  id: 'i$cost$checked',
  listId: 'l',
  text: 't',
  isChecked: checked,
  position: 0,
  createdBy: 'u',
  updatedAt: DateTime.utc(2026),
  estimatedCost: cost,
);

void main() {
  test('planned sums every price, spent only the checked ones', () {
    final List<ListItem> items = [
      _item(cost: 1000),
      _item(cost: 2500, checked: true),
      _item(cost: 500, checked: true),
    ];
    expect(plannedTotal(items), 4000);
    expect(spentTotal(items), 3000);
  });

  test('items without a price count as 0', () {
    final List<ListItem> items = [_item(), _item(checked: true)];
    expect(plannedTotal(items), 0);
    expect(spentTotal(items), 0);
    expect(plannedTotal(const []), 0);
  });

  test('no budget gives no summary', () {
    expect(listBudgetFromItems(null, [_item(cost: 100)]), isNull);
  });

  test('within budget: remaining is budget minus planned', () {
    final ListBudget b = listBudgetFromItems(10000, [
      _item(cost: 3000, checked: true),
      _item(cost: 2000),
    ])!;
    expect(b.planned, 5000);
    expect(b.spent, 3000);
    expect(b.remaining, 5000);
    expect(b.isOver, isFalse);
    expect(b.overBy, 0);
    expect(b.spentFraction, closeTo(0.3, 1e-9));
    expect(b.plannedFraction, closeTo(0.5, 1e-9));
  });

  test('planned equal to budget is not over', () {
    final ListBudget b = listBudgetFromItems(5000, [_item(cost: 5000)])!;
    expect(b.isOver, isFalse);
    expect(b.remaining, 0);
  });

  test('over budget: negative remaining and fractions clamp to 1', () {
    final ListBudget b = listBudgetFromItems(5000, [
      _item(cost: 4000, checked: true),
      _item(cost: 3000),
    ])!;
    expect(b.isOver, isTrue);
    expect(b.remaining, -2000);
    expect(b.overBy, 2000);
    expect(b.plannedFraction, 1);
    expect(b.spentFraction, closeTo(0.8, 1e-9));
  });

  test('a zero budget has empty fractions with nothing planned', () {
    final ListBudget empty = listBudgetFromItems(0, const [])!;
    expect(empty.isOver, isFalse);
    expect(empty.plannedFraction, 0);
    final ListBudget some = listBudgetFromItems(0, [_item(cost: 1)])!;
    expect(some.isOver, isTrue);
    expect(some.plannedFraction, 1);
  });
}
