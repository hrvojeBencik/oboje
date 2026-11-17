import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show Payer;
import '../../../attachments/domain/entities/attachment.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';

part 'add_transaction_state.freezed.dart';

/// Which kind of money movement `AddTransactionSheet` is creating.
/// Mapped to `TransactionType` on submit (add_transaction_cubit.dart):
/// [fund] always becomes `fundDeposit` — withdrawals happen from
/// `FundDetailScreen` (Task 3), never from this sheet.
enum AddTransactionType { expense, income, fund }

/// UI state for `AddTransactionCubit` (add_transaction_cubit.dart),
/// matching `AddExpense.dc.html`.
@freezed
sealed class AddTransactionState with _$AddTransactionState {
  /// [amountInput] is the raw numpad-built string (`''`, `'64'`,
  /// `'64,3'`); parse it with `parseMoney` (../../../../core/util/money.dart)
  /// for the amount in minor units. [categories] is filtered by
  /// `type`/kind and ordered most-used-first by the sheet; [funds] backs
  /// the chip row instead when [type] is `fund`, which also hides the
  /// payer segment (fund deposits are always `Payer.shared`).
  /// [myShareBps] is the signed-in user's share of an expense in basis
  /// points (5000 = split in half); the cubit stores it as user1's share.
  /// [partnerName] is `null` until the one-shot profile lookup resolves.
  /// [fundBalance] is a one-shot load of the selected fund's balance
  /// (minor units) when the sheet opens with a `fundId` prefilled — used
  /// by the withdraw-amount guard and its "Available: € x" caption; it
  /// does not track later changes to the fund's balance (see
  /// `AddTransactionCubit._loadFundBalance`). [errorCode] is a
  /// `FinanceFailure.code` (../../domain/finance_failure.dart), `'unknown'`
  /// for anything else thrown by `submit`, or `'timeout'` when the
  /// submit watchdog fires; it's set (with [submitting] reset to
  /// `false`) instead of replacing this state with a separate failure
  /// state, so the user's input survives a failed save. Cleared via
  /// `AddTransactionCubit.clearError` once the sheet has shown it.
  /// [receipts] are the photos attached to the transaction so far.
  const factory AddTransactionState.editing({
    required AddTransactionType type,
    required String amountInput,
    String? categoryId,
    String? fundId,
    required Payer payer,
    required DateTime date,
    @Default('') String note,
    @Default(5000) int myShareBps,
    @Default(false) bool submitting,
    @Default(<Category>[]) List<Category> categories,
    @Default(<Fund>[]) List<Fund> funds,
    String? partnerName,
    int? fundBalance,
    String? errorCode,
    @Default(<Attachment>[]) List<Attachment> receipts,
  }) = AddTransactionEditing;

  const factory AddTransactionState.saved(Transaction transaction) =
      AddTransactionSaved;

  /// The transaction being edited was deleted from inside the sheet.
  const factory AddTransactionState.deleted() = AddTransactionDeleted;
}
