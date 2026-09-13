import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';

/// Pure display rules for `TransactionRow` (transaction_row.dart), kept
/// out of that file to stay within its line budget. See
/// `TransactionRow`'s doc comment for the rules these implement.
extension TransactionRowStyle on Transaction {
  String monogramName(Category? category, Fund? fund) =>
      category?.name ?? fund?.name ?? '';

  String title(AppLocalizations l10n, Category? category, Fund? fund) {
    if (note != null && note!.isNotEmpty) return note!;
    if (type == TransactionType.fundDeposit) return l10n.deposit;
    if (type == TransactionType.fundWithdrawal) return l10n.withdraw;
    return monogramName(category, fund);
  }

  String _payerLabel(
    AppLocalizations l10n,
    String? myName,
    String? partnerName,
  ) {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    return switch (paidBy) {
      Payer.shared => l10n.payerShared,
      Payer.user1 =>
        current.isUser1 ? (myName ?? l10n.payerMe) : (partnerName ?? ''),
      Payer.user2 =>
        current.isUser1 ? (partnerName ?? '') : (myName ?? l10n.payerMe),
    };
  }

  String caption(
    AppLocalizations l10n,
    Category? category,
    Fund? fund,
    String? myName,
    String? partnerName,
  ) {
    switch (type) {
      case TransactionType.income:
        return l10n.typeIncome;
      case TransactionType.fundDeposit:
        return '→ ${fund?.name ?? ''}';
      case TransactionType.fundWithdrawal:
        return '← ${fund?.name ?? ''}';
      case TransactionType.expense:
        final String name = category?.name ?? '';
        return paidBy == Payer.shared
            ? '$name · ${l10n.payerShared}'
            : '$name · ${l10n.paidBy(_payerLabel(l10n, myName, partnerName))}';
    }
  }

  bool get isTransfer =>
      type == TransactionType.fundDeposit ||
      type == TransactionType.fundWithdrawal;

  int get signedAmount =>
      (type == TransactionType.expense ||
          type == TransactionType.fundWithdrawal)
      ? -amount
      : amount;

  bool get showSign =>
      type == TransactionType.income || type == TransactionType.fundDeposit;

  Color amountColor() {
    if (isTransfer) return AppColors.textMuted;
    if (type == TransactionType.income) return AppColors.finance;
    return AppColors.textPrimary;
  }
}
