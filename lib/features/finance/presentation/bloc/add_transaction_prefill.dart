import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../domain/entities/transaction.dart';
import 'add_transaction_state.dart';

/// Pre-filled values for `AddTransactionCubit`
/// (add_transaction_cubit.dart) when its sheet is opened from somewhere
/// other than the FAB: [PurchaseToExpenseBridge]
/// (../../data/purchase_to_expense_bridge.dart) prefills the amount, a
/// note and the source list item id from a purchased item;
/// `FundDetailScreen`'s Deposit/Withdraw buttons set [fundId] and
/// [initialType] (`AddTransactionType.fund`), Withdraw also pinning
/// [fixedType] to `TransactionType.fundWithdrawal`; and tapping a
/// transaction on `FinanceScreen` opens it in edit mode via [existing].
class AddTransactionPrefill {
  const AddTransactionPrefill({
    this.amountMinor,
    this.note,
    this.sourceItemId,
    this.categoryId,
    this.categoryHints = const <String>[],
    this.fundId,
    this.initialType,
    this.fixedType,
    this.payer,
    this.occurredOn,
    this.warrantyUntil,
    this.editing,
  });

  final int? amountMinor;
  final String? note;
  final String? sourceItemId;
  final String? categoryId;

  /// Category names to look for when [categoryId] is unset (matched
  /// case- and diacritic-insensitively against the expense categories,
  /// first hint wins); if none matches, the sheet's usual default applies.
  final List<String> categoryHints;
  final String? fundId;

  /// The sheet's initial segment selection. Independent of [fixedType]:
  /// Deposit sets this to `fund` alone (the segment stays switchable,
  /// defaulting to `fundDeposit` on submit); Withdraw and [existing] also
  /// set [fixedType].
  final AddTransactionType? initialType;

  /// When set, the sheet's type segment is locked (matches [initialType],
  /// not switchable) and `submit()` uses this exact `TransactionType`
  /// instead of deriving one from the segment — needed for Withdraw
  /// (`fundWithdrawal`, since the segment alone can't distinguish it from
  /// a deposit) and for [existing] (preserving the transaction's exact
  /// type across an edit).
  final TransactionType? fixedType;
  final Payer? payer;
  final DateTime? occurredOn;
  final DateTime? warrantyUntil;

  /// Set by [existing]: `submit()` calls `updateTransaction` on this
  /// transaction's id instead of `addTransaction`.
  final Transaction? editing;

  /// Prefill for editing [transaction]: every field seeded from it, type
  /// pinned via [fixedType] so saving can't silently change what kind of
  /// row it is.
  factory AddTransactionPrefill.existing(Transaction transaction) =>
      AddTransactionPrefill(
        amountMinor: transaction.amount,
        note: transaction.note,
        categoryId: transaction.categoryId,
        fundId: transaction.fundId,
        initialType: switch (transaction.type) {
          TransactionType.expense => AddTransactionType.expense,
          TransactionType.income => AddTransactionType.income,
          TransactionType.fundDeposit ||
          TransactionType.fundWithdrawal => AddTransactionType.fund,
          // A settlement can't be created from the sheet, but editing one
          // still routes through here; `fixedType` (below) keeps it a
          // settlement regardless of this initial segment, and the
          // segment is locked whenever `fixedType` is set.
          TransactionType.settlement => AddTransactionType.expense,
        },
        fixedType: transaction.type,
        payer: transaction.paidBy,
        occurredOn: transaction.occurredOn,
        warrantyUntil: transaction.warrantyUntil,
        editing: transaction,
      );
}
