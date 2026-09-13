import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../domain/entities/transaction.dart';
import '../bloc/add_transaction_cubit.dart';
import '../bloc/add_transaction_prefill.dart';
import '../bloc/add_transaction_state.dart';
import 'amount_display.dart';
import 'category_chip_row.dart';
import 'date_chip.dart';
import 'note_field.dart';
import 'payer_segment.dart';

/// Opens `AddTransactionSheet`, matching `AddExpense.dc.html`. Resolves
/// once the sheet is dismissed, with the saved `Transaction` if Save
/// succeeded (used by `PurchaseToExpenseBridge`
/// (../../data/purchase_to_expense_bridge.dart) to link it back onto the
/// source list item), or `null` otherwise.
Future<Transaction?> showAddTransactionSheet(
  BuildContext context, {
  AddTransactionPrefill? prefill,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final AddTransactionCubit cubit = getIt<AddTransactionCubit>(param1: prefill)
    ..start();
  return AppBottomSheet.show<Transaction>(
    context,
    title: cubit.isEditing
        ? l10n.editTransactionTitle
        : l10n.addTransactionTitle,
    child: BlocProvider<AddTransactionCubit>.value(
      value: cubit,
      child: const AddTransactionSheet(),
    ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// Sheet body: type segment, amount, category/fund chips, payer, date/
/// receipt/note chips and the numpad. Pops itself with the saved
/// transaction once `AddTransactionCubit` emits `saved`.
class AddTransactionSheet extends StatelessWidget {
  const AddTransactionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<AddTransactionCubit, AddTransactionState>(
      listener: (BuildContext context, AddTransactionState state) {
        switch (state) {
          case AddTransactionSaved(:final transaction):
            Navigator.of(context).pop(transaction);
          case AddTransactionFailure():
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.genericError)));
          case AddTransactionEditing():
            break;
        }
      },
      builder: (BuildContext context, AddTransactionState state) {
        if (state is! AddTransactionEditing) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return _AddTransactionForm(state: state);
      },
    );
  }
}

class _AddTransactionForm extends StatefulWidget {
  const _AddTransactionForm({required this.state});

  final AddTransactionEditing state;

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm> {
  bool _noteExpanded = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddTransactionCubit cubit = context.read<AddTransactionCubit>();
    final AddTransactionEditing state = widget.state;
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    final bool isFund = state.type == AddTransactionType.fund;
    final int? amount = parseMoney(state.amountInput);
    final bool canSave =
        amount != null &&
        amount > 0 &&
        (isFund ? state.fundId != null : state.categoryId != null) &&
        !state.submitting;
    final bool showNote = _noteExpanded || state.note.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s16,
      children: [
        _FormTop(state: state, cubit: cubit, currency: currency),
        Wrap(
          spacing: AppSizes.s8,
          runSpacing: AppSizes.s8,
          children: [
            DateChip(date: state.date, onChanged: cubit.selectDate),
            // Attachments for transactions are M5: shown, but inert.
            Opacity(opacity: 0.5, child: AppChip(label: l10n.receipt)),
            AppChip(
              label: l10n.note,
              selected: showNote,
              onTap: () => setState(() => _noteExpanded = true),
            ),
          ],
        ),
        if (showNote)
          NoteField(initialValue: state.note, onChanged: cubit.noteChanged),
        AppAmountNumpad(onKey: cubit.keyPressed),
        AppButton(
          label: l10n.save,
          variant: AppButtonVariant.finance,
          onPressed: canSave ? cubit.submit : null,
        ),
      ],
    );
  }
}

/// Type segment + amount display + category/fund chips + payer segment,
/// split out of `_AddTransactionFormState.build` to keep it short. Purely
/// presentational: all state lives in [state]/[cubit].
class _FormTop extends StatelessWidget {
  const _FormTop({
    required this.state,
    required this.cubit,
    required this.currency,
  });

  final AddTransactionEditing state;
  final AddTransactionCubit cubit;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isFund = state.type == AddTransactionType.fund;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s16,
      children: [
        IgnorePointer(
          ignoring: cubit.typeLocked,
          child: Opacity(
            opacity: cubit.typeLocked ? 0.6 : 1,
            child: AppSegmentedControl(
              segments: [l10n.typeExpense, l10n.typeIncome, l10n.typeFund],
              selectedIndex: state.type.index,
              onChanged: (int i) =>
                  cubit.typeChanged(AddTransactionType.values[i]),
            ),
          ),
        ),
        AmountDisplay(amountInput: state.amountInput, currency: currency),
        CategoryChipRow(
          type: state.type,
          categories: state.categories,
          funds: state.funds,
          selectedCategoryId: state.categoryId,
          selectedFundId: state.fundId,
          onSelectCategory: cubit.selectCategory,
          onSelectFund: cubit.selectFund,
        ),
        if (!isFund)
          PayerSegment(
            partnerName: state.partnerName ?? '',
            payer: state.payer,
            mePayer: cubit.mePayer,
            partnerPayer: cubit.partnerPayer,
            onChanged: cubit.selectPayer,
          ),
      ],
    );
  }
}
