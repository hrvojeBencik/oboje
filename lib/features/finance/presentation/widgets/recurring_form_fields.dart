import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show Frequency, Payer;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../bloc/add_transaction_state.dart' show AddTransactionType;
import 'amount_display.dart';
import 'category_chip_row.dart';
import 'date_chip.dart';
import 'note_field.dart';
import 'payer_segment.dart';

/// The stateless field layout for `RecurringFormSheet`
/// (recurring_form_sheet.dart), split out to keep that file within its
/// line budget: type segment, amount, category/fund chips, payer,
/// frequency segment, first-run date and note, then Save.
class RecurringFormFields extends StatelessWidget {
  const RecurringFormFields({
    super.key,
    required this.type,
    required this.onTypeChanged,
    required this.amountInput,
    required this.onAmountKey,
    required this.categories,
    required this.funds,
    required this.categoryId,
    required this.fundId,
    required this.onSelectCategory,
    required this.onSelectFund,
    required this.payer,
    required this.mePayer,
    required this.partnerPayer,
    required this.partnerName,
    required this.onPayerChanged,
    required this.frequency,
    required this.onFrequencyChanged,
    required this.firstRun,
    required this.onFirstRunChanged,
    required this.note,
    required this.onNoteChanged,
    required this.canSave,
    required this.onSave,
  });

  final AddTransactionType type;
  final ValueChanged<AddTransactionType> onTypeChanged;
  final String amountInput;
  final ValueChanged<String> onAmountKey;
  final List<Category> categories;
  final List<Fund> funds;
  final String? categoryId;
  final String? fundId;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onSelectFund;
  final Payer payer;
  final Payer mePayer;
  final Payer partnerPayer;
  final String partnerName;
  final ValueChanged<Payer> onPayerChanged;
  final Frequency frequency;
  final ValueChanged<Frequency> onFrequencyChanged;
  final DateTime firstRun;
  final ValueChanged<DateTime> onFirstRunChanged;
  final String note;
  final ValueChanged<String> onNoteChanged;
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    final bool isFund = type == AddTransactionType.fund;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s16,
      children: [
        _TypeAndFrequency(
          type: type,
          onTypeChanged: onTypeChanged,
          frequency: frequency,
          onFrequencyChanged: onFrequencyChanged,
        ),
        AmountDisplay(amountInput: amountInput, currency: currency),
        CategoryChipRow(
          type: type,
          categories: categories,
          funds: funds,
          selectedCategoryId: categoryId,
          selectedFundId: fundId,
          onSelectCategory: onSelectCategory,
          onSelectFund: onSelectFund,
        ),
        if (!isFund)
          PayerSegment(
            partnerName: partnerName,
            payer: payer,
            mePayer: mePayer,
            partnerPayer: partnerPayer,
            onChanged: onPayerChanged,
          ),
        _FirstRunRow(date: firstRun, onChanged: onFirstRunChanged),
        NoteField(initialValue: note, onChanged: onNoteChanged),
        AppAmountNumpad(onKey: onAmountKey),
        AppButton(
          label: l10n.save,
          variant: AppButtonVariant.finance,
          onPressed: canSave ? onSave : null,
        ),
      ],
    );
  }
}

/// Type (Expense/Income/Fund) and frequency (Weekly/Monthly/Yearly)
/// segmented controls stacked together, kept in one widget purely to
/// keep [RecurringFormFields.build] short.
class _TypeAndFrequency extends StatelessWidget {
  const _TypeAndFrequency({
    required this.type,
    required this.onTypeChanged,
    required this.frequency,
    required this.onFrequencyChanged,
  });

  final AddTransactionType type;
  final ValueChanged<AddTransactionType> onTypeChanged;
  final Frequency frequency;
  final ValueChanged<Frequency> onFrequencyChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s16,
      children: [
        AppSegmentedControl(
          segments: [l10n.typeExpense, l10n.typeIncome, l10n.typeFund],
          selectedIndex: type.index,
          onChanged: (int i) => onTypeChanged(AddTransactionType.values[i]),
        ),
        AppSegmentedControl(
          segments: [
            l10n.frequencyWeekly,
            l10n.frequencyMonthly,
            l10n.frequencyYearly,
          ],
          selectedIndex: frequency.index,
          onChanged: (int i) => onFrequencyChanged(Frequency.values[i]),
        ),
      ],
    );
  }
}

/// "First run" label plus its date chip, split out of
/// [RecurringFormFields.build] to keep it short.
class _FirstRunRow extends StatelessWidget {
  const _FirstRunRow({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Text(l10n.firstRun, style: AppTextStyles.label),
        const SizedBox(width: AppSizes.s12),
        DateChip(date: date, onChanged: onChanged),
      ],
    );
  }
}
