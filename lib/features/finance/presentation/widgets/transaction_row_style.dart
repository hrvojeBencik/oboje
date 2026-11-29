import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_avatar.dart';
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

  /// Whether [payer] is the signed-in user shown by the self word (no
  /// display name known), which needs its own grammatical form.
  bool _isSelf(Payer payer, String? myName) {
    if (myName != null || payer == Payer.shared) return false;
    final bool isUser1 = getIt<CurrentPartnership>().isUser1;
    return (payer == Payer.user1) == isUser1;
  }

  String _labelFor(
    Payer payer,
    AppLocalizations l10n,
    String? myName,
    String? partnerName,
  ) {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    return switch (payer) {
      Payer.shared => l10n.payerShared,
      Payer.user1 =>
        current.isUser1
            ? (myName ?? l10n.payerMe)
            : (partnerName ?? l10n.formerPartner),
      Payer.user2 =>
        current.isUser1
            ? (partnerName ?? l10n.formerPartner)
            : (myName ?? l10n.payerMe),
    };
  }

  String _payerLabel(
    AppLocalizations l10n,
    String? myName,
    String? partnerName,
  ) => _labelFor(paidBy, l10n, myName, partnerName);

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
      // 1.0's settle-up transfers are never listed (the repository hides
      // them); if one ever reaches a row it reads like an expense.
      case TransactionType.settlement:
      case TransactionType.expense:
        final String name = category?.name ?? '';
        // Nobody to tell the user apart from while they are on their own.
        if (getIt<CurrentPartnership>().isSolo) return name;
        if (paidBy == Payer.shared) return '$name · ${l10n.payerShared}';
        if (_isSelf(paidBy, myName)) return '$name · ${l10n.paidByYou}';
        return '$name · ${l10n.paidBy(_payerLabel(l10n, myName, partnerName))}';
    }
  }

  bool get isTransfer =>
      type == TransactionType.fundDeposit ||
      type == TransactionType.fundWithdrawal ||
      type == TransactionType.settlement;

  /// TransactionRow README: expenses carry no sign and no colour; a
  /// withdrawal (money leaving a fund) keeps its minus.
  int get signedAmount =>
      type == TransactionType.fundWithdrawal ? -amount : amount;

  /// Who paid, as an avatar tone: `null` for a joint (shared) payment, for
  /// income and transfers, and while the user is on their own, which show
  /// no avatar.
  AppAvatarTone? get payerTone {
    if (type != TransactionType.expense ||
        paidBy == Payer.shared ||
        getIt<CurrentPartnership>().isSolo) {
      return null;
    }
    final bool user1 = getIt<CurrentPartnership>().isUser1;
    final bool mine = (paidBy == Payer.user1) == user1;
    return mine ? AppAvatarTone.me : AppAvatarTone.partner;
  }

  /// The leading tile's colours (TransactionRow preview): tinted by who
  /// paid, `positive` for income, neutral for joint payments and
  /// transfers.
  (Color, Color) tileColors(AppColorTokens colors) {
    if (type == TransactionType.income) {
      return (colors.positiveSoft, colors.positive);
    }
    return switch (payerTone) {
      AppAvatarTone.me => (colors.accentSoft, colors.accentText),
      AppAvatarTone.partner => (colors.partnerSoft, colors.partner),
      _ => (colors.surfaceAlt, isTransfer ? colors.textMuted : colors.text),
    };
  }

  bool get showSign =>
      type == TransactionType.income || type == TransactionType.fundDeposit;

  Color amountColor(AppColorTokens colors) {
    if (isTransfer) return colors.textMuted;
    if (type == TransactionType.income) return colors.positive;
    return colors.text;
  }
}
