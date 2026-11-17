import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/transaction_day_group.dart';
import 'transaction_row.dart';

/// One day's caption ("TODAY · THU 10 SEP" / "YESTERDAY · WED 9 SEP" /
/// "MON 8 SEP", spec §5.2) plus an `AppCard` of swipe-to-delete
/// [TransactionRow]s, matching `FinanceTransactions.dc.html`.
class TransactionGroup extends StatelessWidget {
  const TransactionGroup({
    super.key,
    required this.group,
    required this.categoriesById,
    required this.fundsById,
    required this.currency,
    required this.myName,
    required this.partnerName,
    required this.today,
    this.receiptIds = const <String>{},
    required this.onTap,
    required this.onDelete,
  });

  final TransactionDayGroup group;
  final Map<String, Category> categoriesById;
  final Map<String, Fund> fundsById;
  final String currency;
  final String? myName;
  final String? partnerName;

  /// `FinanceLoaded.today` (`Clock.now()` at the last rebuild), used
  /// instead of `DateTime.now()` so "today"/"yesterday" labelling is
  /// testable and consistent with the rest of the cubit's clock.
  final DateTime today;

  /// Ids of the transactions that have a receipt photo.
  final Set<String> receiptIds;
  final ValueChanged<Transaction> onTap;
  final ValueChanged<String> onDelete;

  String _label(AppLocalizations l10n) {
    final DateTime todayDate = DateTime(today.year, today.month, today.day);
    final DateTime yesterday = todayDate.subtract(const Duration(days: 1));
    final String formatted = DateFormat('EEE d MMM')
        .format(group.day)
        .toUpperCase();
    if (group.day == todayDate) return '${l10n.todayLabel} · $formatted';
    if (group.day == yesterday) return '${l10n.yesterdayLabel} · $formatted';
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = group.transactions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_label(l10n), style: context.textStyles.overline),
        const SizedBox(height: AppSpacing.space2),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < count; i++)
                Dismissible(
                  key: ValueKey(group.transactions[i].id),
                  direction: DismissDirection.endToStart,
                  onUpdate: AppHaptics.swipeThreshold,
                  onDismissed: (_) => onDelete(group.transactions[i].id),
                  background: const _DeleteBackground(),
                  child: TransactionRow(
                    transaction: group.transactions[i],
                    category: categoriesById[group.transactions[i].categoryId],
                    fund: fundsById[group.transactions[i].fundId],
                    currency: currency,
                    myName: myName,
                    partnerName: partnerName,
                    showDivider: i < count - 1,
                    hasReceipt: receiptIds.contains(group.transactions[i].id),
                    onTap: () => onTap(group.transactions[i]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.space6),
      color: context.colors.negativeSoft,
      child: Icon(Icons.delete_outline, color: context.colors.negative),
    );
  }
}
