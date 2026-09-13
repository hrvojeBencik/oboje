import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/transaction.dart';
import '../bloc/add_transaction_prefill.dart';
import 'add_transaction_sheet.dart';
import 'fund_history_row.dart';

/// "History" heading + an `AppCard` of [FundHistoryRow]s, matching
/// `FundDetail.dc.html`. Tapping a row opens it for editing, same as a
/// row on `FinanceScreen`'s Transactions segment.
class FundHistorySection extends StatelessWidget {
  const FundHistorySection({
    super.key,
    required this.history,
    required this.currency,
    required this.myName,
    required this.partnerName,
  });

  final List<Transaction> history;
  final String currency;
  final String? myName;
  final String? partnerName;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s12,
      children: [
        Text(l10n.history, style: AppTextStyles.heading),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < history.length; i++)
                FundHistoryRow(
                  transaction: history[i],
                  currency: currency,
                  myName: myName,
                  partnerName: partnerName,
                  showDivider: i < history.length - 1,
                  onTap: () => showAddTransactionSheet(
                    context,
                    prefill: AddTransactionPrefill.existing(history[i]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
