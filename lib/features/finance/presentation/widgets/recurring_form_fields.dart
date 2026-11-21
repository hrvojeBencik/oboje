import '../../../../core/session/currency_scope.dart';

import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show Frequency, Payer;
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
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
    required this.isSubscription,
    required this.onSubscriptionChanged,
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
  final bool isSubscription;
  final ValueChanged<bool> onSubscriptionChanged;
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = context.partnershipCurrency;
    final bool isFund = type == AddTransactionType.fund;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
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
        // Slides away for income and fund deposits, which can't be one.
        AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.durationBase),
          curve: AppMotion.easeStandard,
          alignment: Alignment.topCenter,
          child: type == AddTransactionType.expense
              ? _SubscriptionRow(
                  value: isSubscription,
                  onChanged: onSubscriptionChanged,
                )
              : const SizedBox(width: double.infinity),
        ),
        NoteField(initialValue: note, onChanged: onNoteChanged),
        AppAmountNumpad(onKey: onAmountKey),
        AppButton(
          label: l10n.save,
          variant: AppButtonVariant.finance,
          onPressed: canSave ? onSave : null,
          haptic: false,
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
      spacing: AppSpacing.space4,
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
        Text(l10n.firstRun, style: context.textStyles.label),
        const SizedBox(width: AppSpacing.space3),
        DateChip(date: date, onChanged: onChanged),
      ],
    );
  }
}

/// "Subscription" with its hint and a switch: files the rule under
/// Subscriptions on the Recurring screen instead of Bills.
class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        AppHaptics.selection();
        onChanged(!value);
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recurringSubscription,
                  style: context.textStyles.label,
                ),
                Text(
                  l10n.recurringSubscriptionHint,
                  style: context.textStyles.caption,
                ),
              ],
            ),
          ),
          Switch(
            key: const Key('recurringSubscriptionSwitch'),
            value: value,
            activeTrackColor: context.colors.accent,
            onChanged: (bool v) {
              AppHaptics.selection();
              onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}
