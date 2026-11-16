import '../entities/list_item.dart';

/// Sum of the prices of every item. Items without a price count as 0.
/// The caller passes only non-deleted items (repositories never emit
/// soft-deleted ones).
int plannedTotal(Iterable<ListItem> items) =>
    items.fold(0, (int sum, ListItem i) => sum + (i.estimatedCost ?? 0));

/// Sum of the prices of the checked items.
int spentTotal(Iterable<ListItem> items) => items.fold(
  0,
  (int sum, ListItem i) => sum + (i.isChecked ? (i.estimatedCost ?? 0) : 0),
);

/// A list's budget against what is planned and spent, all in minor units.
class ListBudget {
  const ListBudget({
    required this.budget,
    required this.planned,
    required this.spent,
  });

  final int budget;
  final int planned;
  final int spent;

  /// Budget minus planned; negative when over budget.
  int get remaining => budget - planned;

  bool get isOver => planned > budget;

  /// Amount planned beyond the budget, 0 when within it.
  int get overBy => isOver ? planned - budget : 0;

  /// Fraction of the budget that is spent, clamped to 0..1. A zero budget
  /// reads as full when anything is spent, empty otherwise.
  double get spentFraction => _fraction(spent);

  /// Fraction of the budget that is planned, clamped to 0..1.
  double get plannedFraction => _fraction(planned);

  double _fraction(int value) {
    if (budget <= 0) return value > 0 ? 1 : 0;
    return (value / budget).clamp(0.0, 1.0);
  }
}

/// The budget summary for [budget] given [planned] and [spent] totals, or
/// `null` when the list has no budget.
ListBudget? listBudget({
  required int? budget,
  required int planned,
  required int spent,
}) => budget == null
    ? null
    : ListBudget(budget: budget, planned: planned, spent: spent);

/// Same as [listBudget], deriving the totals from [items].
ListBudget? listBudgetFromItems(int? budget, Iterable<ListItem> items) =>
    listBudget(
      budget: budget,
      planned: plannedTotal(items),
      spent: spentTotal(items),
    );
