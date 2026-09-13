import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/transaction.dart';

/// One row of a fund's history, matching `FundDetail.dc.html`: "Deposit"
/// / "Withdraw" (plus " – {note}" when a note was recorded), a "{date} ·
/// {payer}" caption, and the signed amount — a deposit in the default
/// text colour, a withdrawal in [AppColors.danger].
class FundHistoryRow extends StatelessWidget {
  const FundHistoryRow({
    super.key,
    required this.transaction,
    required this.currency,
    required this.myName,
    required this.partnerName,
    this.showDivider = true,
    this.onTap,
  });

  final Transaction transaction;
  final String currency;
  final String? myName;
  final String? partnerName;
  final bool showDivider;
  final VoidCallback? onTap;

  String _title(AppLocalizations l10n) {
    final bool isDeposit = transaction.type == TransactionType.fundDeposit;
    final String base = isDeposit ? l10n.deposit : l10n.withdraw;
    final String? note = transaction.note;
    return (note == null || note.isEmpty) ? base : '$base – $note';
  }

  String _payerLabel(AppLocalizations l10n) {
    final CurrentPartnership current = getIt<CurrentPartnership>();
    return switch (transaction.paidBy) {
      Payer.shared => l10n.payerShared,
      Payer.user1 =>
        current.isUser1 ? (myName ?? l10n.payerMe) : (partnerName ?? ''),
      Payer.user2 =>
        current.isUser1 ? (partnerName ?? '') : (myName ?? l10n.payerMe),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isDeposit = transaction.type == TransactionType.fundDeposit;
    final int signed = isDeposit ? transaction.amount : -transaction.amount;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.s16,
              vertical: 14,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_title(l10n), style: AppTextStyles.label),
                      Text(
                        '${DateFormat('d MMM').format(transaction.occurredOn)} · ${_payerLabel(l10n)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  formatMoney(signed, currency: currency, showSign: isDeposit),
                  style: AppTextStyles.amount(16).copyWith(
                    color: isDeposit ? AppColors.textPrimary : AppColors.danger,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}
