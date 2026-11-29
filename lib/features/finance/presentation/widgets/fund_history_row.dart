import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/transaction.dart';

/// One row of a fund's history, matching `FundDetail.dc.html`: "Deposit"
/// / "Withdraw" (plus " – {note}" when a note was recorded), a "{date} ·
/// {payer}" caption, and the signed amount — a deposit in the default
/// text colour, a withdrawal in the `negative` token colour.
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
        current.isUser1
            ? (myName ?? l10n.payerMe)
            : (partnerName ?? l10n.formerPartner),
      Payer.user2 =>
        current.isUser1
            ? (partnerName ?? l10n.formerPartner)
            : (myName ?? l10n.payerMe),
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
              horizontal: AppSpacing.space4,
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
                      Text(_title(l10n), style: context.textStyles.label),
                      Text(
                        context.isSolo
                            ? DateFormat('d MMM').format(transaction.occurredOn)
                            : '${DateFormat('d MMM').format(transaction.occurredOn)} · ${_payerLabel(l10n)}',
                        style: context.textStyles.caption,
                      ),
                    ],
                  ),
                ),
                Text(
                  formatMoney(signed, currency: currency, showSign: isDeposit),
                  style: context.textStyles
                      .amount(16)
                      .copyWith(
                        color: isDeposit
                            ? context.colors.text
                            : context.colors.negative,
                      ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: context.colors.line),
      ],
    );
  }
}
