import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show TransactionType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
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
              horizontal: AppSizes.s16,
              vertical: 14,
            ),
            child: Row(
              children: [
                if (transaction.type == TransactionType.settlement)
                  Container(
                    width: AppSizes.avatarMd,
                    height: AppSizes.avatarMd,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: const Icon(
                      Icons.swap_horiz,
                      color: AppColors.textMuted,
                    ),
                  )
                else
                  CategoryMonogram(
                    name: transaction.monogramName(category, fund),
                  ),
                const SizedBox(width: AppSizes.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        transaction.title(l10n, category, fund),
                        style: AppTextStyles.label,
                      ),
                      Text(
                        transaction.caption(
                          l10n,
                          category,
                          fund,
                          myName,
                          partnerName,
                        ),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.s12),
                Text(
                  formatMoney(
                    transaction.signedAmount,
                    currency: currency,
                    showSign: transaction.showSign,
                  ),
                  style: AppTextStyles.amount(16)
                      .copyWith(color: transaction.amountColor()),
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
