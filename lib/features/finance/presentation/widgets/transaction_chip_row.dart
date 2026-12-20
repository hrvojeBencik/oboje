import 'package:flutter/material.dart';

import '../../../plus/presentation/widgets/plus_badge.dart';

import 'package:intl/intl.dart';

import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_flash_highlight.dart';
import '../../../receipts/presentation/widgets/warranty_chip.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../bloc/add_transaction_cubit.dart';
import '../bloc/add_transaction_state.dart';
import 'category_monogram.dart';
import 'fund_emoji.dart';
import 'transaction_pickers.dart';

/// The horizontally scrollable chips under the title field. Each shows its
/// current value and opens a small picker: Category (Fund for a fund
/// transaction), Paid by, Date, Repeat (new
/// transactions only), and the receipt chip, which opens the camera / library chooser via
/// [onReceiptTap].
class TransactionChipRow extends StatelessWidget {
  const TransactionChipRow({
    super.key,
    required this.state,
    required this.cubit,
    required this.currency,
    required this.onReceiptTap,
    this.dateFlash = 0,
  });

  final AddTransactionEditing state;
  final AddTransactionCubit cubit;
  final String currency;
  final VoidCallback onReceiptTap;

  /// A new non-zero value flashes the date chip (a receipt scan filled it).
  final int dateFlash;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isFund = state.type == AddTransactionType.fund;
    final String partner = state.partnerName ?? l10n.formerPartner;
    final DateTime now = DateTime.now();
    final int daysAgo = calendarDaysBetween(state.date, now);
    final bool isToday = daysAgo == 0;
    final bool isYesterday = daysAgo == 1;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          if (isFund)
            _fundChip(context, l10n)
          else
            _categoryChip(context, l10n),
          // On their own the user is the only one who can have paid.
          if (!isFund && !context.isSolo)
            AppChip(
              key: const Key('paidByChip'),
              icon: const Icon(Icons.person_outline),
              label: state.payer == Payer.shared
                  ? l10n.payerShared
                  : state.payer == cubit.mePayer
                  ? l10n.chipPaidByYou
                  : l10n.chipPaidBy(partner),
              onTap: () => showPaidByPicker(context, cubit, state),
            ),
          AppFlashHighlight(
            trigger: dateFlash,
            radius: AppRadius.radiusPill,
            child: AppChip(
              key: const Key('dateChip'),
              icon: const Icon(Icons.calendar_today_outlined),
              label: isToday
                  ? l10n.today
                  : isYesterday
                  ? l10n.chipDateYesterday
                  : DateFormat('d MMM').format(state.date),
              onTap: () => showDatePickerSheet(context, cubit, state.date),
            ),
          ),
          if (cubit.canRepeat)
            AppChip(
              key: const Key('repeatChip'),
              icon: const Icon(Icons.repeat),
              label: switch (state.repeat) {
                null => l10n.repeat,
                Frequency.weekly => l10n.repeatEveryWeek,
                Frequency.monthly => l10n.repeatEveryMonth,
                Frequency.yearly => l10n.repeatEveryYear,
              },
              selected: state.repeat != null,
              onTap: () => showRepeatPicker(context, cubit, state.repeat),
            ),
          Row(
            spacing: AppSpacing.space1,
            children: [
              AppChip(
                key: const Key('addReceiptChip'),
                icon: const Icon(Icons.attach_file),
                label: state.receipts.isEmpty ? l10n.addReceipt : l10n.receipt,
                selected: state.receipts.isNotEmpty,
                onTap: onReceiptTap,
              ),
              const PlusBadge(),
            ],
          ),
          if (state.type == AddTransactionType.expense &&
              (cubit.prefill?.fixedType == null ||
                  cubit.prefill?.fixedType == TransactionType.expense))
            WarrantyChip(
              expenseDate: state.date,
              warrantyUntil: state.warrantyUntil,
              onSelected: (until, preset) =>
                  cubit.selectWarranty(until, preset: preset),
            ),
        ],
      ),
    );
  }

  Widget _categoryChip(BuildContext context, AppLocalizations l10n) {
    Category? selected;
    for (final Category c in state.categories) {
      if (c.id == state.categoryId) selected = c;
    }
    return AppChip(
      key: const Key('categoryChip'),
      icon: selected == null
          ? const Icon(Icons.category_outlined)
          : CategoryMonogram(
              name: selected.name,
              size: AppSizing.iconSmall,
              background: Colors.transparent,
            ),
      label: selected?.name ?? l10n.chooseCategory,
      onTap: () => showCategoryPicker(context, cubit, state),
    );
  }

  Widget _fundChip(BuildContext context, AppLocalizations l10n) {
    Fund? selected;
    for (final Fund f in state.funds) {
      if (f.id == state.fundId) selected = f;
    }
    return AppChip(
      key: const Key('fundChip'),
      icon: selected == null
          ? const Icon(Icons.savings_outlined)
          : FundGlyph(icon: selected.icon, size: AppSizing.iconSmall),
      label: selected?.name ?? l10n.chooseFund,
      onTap: () => showFundPicker(context, cubit, state),
    );
  }
}
