import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show TransactionType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';
import 'category_monogram.dart';
import 'transaction_row_style.dart';

/// One row in a day's transaction card, matching
/// `FinanceTransactions.dc.html`: a category/fund monogram, a title (the
/// note, falling back to the category/fund name) and caption ("category
/// · paid by X", "category · shared" or "Income"), and a signed,
/// coloured amount. A fund deposit/withdrawal shows an arrow to the fund
/// instead, muted throughout — it's a transfer, not spend. A
/// `settlement` (also a transfer, recorded by "Mark as settled") shows a
/// swap glyph instead of a monogram, with no sign on its amount. Display
/// rules live in `TransactionRowStyle` (transaction_row_style.dart) to
/// keep this file within its line budget.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    required this.category,
    required this.fund,
    required this.currency,
    required this.myName,
    required this.partnerName,
    this.showDivider = true,
    this.onTap,
  });

  final Transaction transaction;
  final Category? category;
  final Fund? fund;
  final String currency;
  final String? myName;
  final String? partnerName;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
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
              children: [
                if (transaction.type == TransactionType.settlement)
                  Container(
                    width: AppSizing.avatar,
                    height: AppSizing.avatar,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.colors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                    ),
                    child: Icon(
                      Icons.swap_horiz,
                      color: context.colors.textMuted,
                    ),
                  )
                else
                  CategoryMonogram(
                    name: transaction.monogramName(category, fund),
                  ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        transaction.title(l10n, category, fund),
                        style: context.textStyles.label,
                      ),
                      Text(
                        transaction.caption(
                          l10n,
                          category,
                          fund,
                          myName,
                          partnerName,
                        ),
                        style: context.textStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Text(
                  formatMoney(
                    transaction.signedAmount,
                    currency: currency,
                    showSign: transaction.showSign,
                  ),
                  style: context.textStyles
                      .amount(16)
                      .copyWith(color: transaction.amountColor(context.colors)),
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
