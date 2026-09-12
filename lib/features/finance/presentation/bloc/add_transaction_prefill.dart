/// Pre-filled values for `AddTransactionCubit`
/// (add_transaction_cubit.dart) when its sheet is opened from somewhere
/// other than the FAB — currently only `PurchaseToExpenseBridge`
/// (../../data/purchase_to_expense_bridge.dart), which prefills the
/// amount, a note and the source list item id from a purchased item.
class AddTransactionPrefill {
  const AddTransactionPrefill({
    required this.amountMinor,
    this.note,
    this.sourceItemId,
    this.categoryId,
  });

  final int amountMinor;
  final String? note;
  final String? sourceItemId;
  final String? categoryId;
}
