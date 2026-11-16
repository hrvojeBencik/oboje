import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../domain/balance.dart';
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
    if (type == TransactionType.settlement) return l10n.settleUpAction;
    if (note != null && note!.isNotEmpty) return note!;
    if (type == TransactionType.fundDeposit) return l10n.deposit;
    if (type == TransactionType.fundWithdrawal) return l10n.withdraw;
    return monogramName(category, fund);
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

  /// The side that did not pay a `settlement` (the creditor), for
  /// `caption`'s "{payer} paid {other}".
  String _otherLabel(
    AppLocalizations l10n,
    String? myName,
    String? partnerName,
  ) {
    final Payer other = switch (paidBy) {
      Payer.user1 => Payer.user2,
      Payer.user2 => Payer.user1,
      Payer.shared => Payer.shared,
    };
    return _labelFor(other, l10n, myName, partnerName);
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
      case TransactionType.settlement:
        return l10n.settlementCaption(
          _payerLabel(l10n, myName, partnerName),
          _otherLabel(l10n, myName, partnerName),
        );
      case TransactionType.expense:
        final String name = category?.name ?? '';
        if (paidBy == Payer.shared) return '$name · ${l10n.payerShared}';
        final String paid =
            '$name · ${l10n.paidBy(_payerLabel(l10n, myName, partnerName))}';
        final String? split = _splitLabel(l10n, partnerName);
        return split == null ? paid : '$paid · $split';
    }
  }

  /// The split, from the signed-in user's view, or `null` when it is the
  /// default 50 / 50 (nothing to say) or the payment is joint.
  String? _splitLabel(AppLocalizations l10n, String? partnerName) {
    if (type != TransactionType.expense ||
        paidBy == Payer.shared ||
        user1ShareBps == evenSplitBps) {
      return null;
    }
    final int mine = getIt<CurrentPartnership>().isUser1
        ? user1ShareBps
        : 10000 - user1ShareBps;
    if (mine >= 10000) return l10n.splitCaptionOnlyMe;
    if (mine <= 0) {
      return l10n.splitCaptionOnlyPartner(partnerName ?? l10n.formerPartner);
    }
    final int pct = (mine / 100).round();
    return l10n.splitCaptionCustom(pct, 100 - pct);
  }

  bool get isTransfer =>
      type == TransactionType.fundDeposit ||
      type == TransactionType.fundWithdrawal ||
      type == TransactionType.settlement;

  /// TransactionRow README: expenses carry no sign and no colour; a
  /// withdrawal (money leaving a fund) keeps its minus.
  int get signedAmount =>
      type == TransactionType.fundWithdrawal ? -amount : amount;

  /// Who paid, as an avatar tone: `null` for a joint (shared) payment and
  /// for income and transfers, which show no avatar.
  AppAvatarTone? get payerTone {
    if (type != TransactionType.expense || paidBy == Payer.shared) {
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
