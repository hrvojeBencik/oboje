import 'entities/list_item.dart';

/// Names tried (in order) when guessing the expense category for a
/// shopping trip: English and Croatian groceries / shopping.
const List<String> kShoppingCategoryHints = <String>[
  'Groceries',
  'Namirnice',
  'Shopping',
  'Kupovina',
];

/// What "Log as expense" prefills from a list's ticked items.
class ListExpenseDraft {
  const ListExpenseDraft({
    required this.amountMinor,
    required this.checkedCount,
    required this.checkedIds,
  });

  /// Sum of the ticked items' prices (minor units); `null` when none of
  /// them has one, so the numpad starts empty.
  final int? amountMinor;

  final int checkedCount;
  final List<String> checkedIds;

  bool get hasChecked => checkedCount > 0;

  factory ListExpenseDraft.fromItems(Iterable<ListItem> items) {
    final List<ListItem> checked = <ListItem>[
      for (final ListItem i in items)
        if (i.isChecked) i,
    ];
    int sum = 0;
    bool anyPrice = false;
    for (final ListItem i in checked) {
      final int? cost = i.estimatedCost;
      if (cost == null || cost <= 0) continue;
      sum += cost;
      anyPrice = true;
    }
    return ListExpenseDraft(
      amountMinor: anyPrice ? sum : null,
      checkedCount: checked.length,
      checkedIds: <String>[for (final ListItem i in checked) i.id],
    );
  }
}
