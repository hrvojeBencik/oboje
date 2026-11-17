import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show Payer;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../../../shared/widgets/app_split_selector.dart';
import '../../../attachments/presentation/widgets/add_photo_tile.dart';
import '../../../attachments/presentation/widgets/attachment_gallery.dart';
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
///
/// Unlike the other finance sheets (`FundFormSheet`, `RecurringFormSheet`,
/// the add-category sheet), this one doesn't go through the shared
/// `AppBottomSheet` (../../../../shared/widgets/app_bottom_sheet.dart):
/// that helper never accounts for the keyboard at all, which is mostly
/// invisible elsewhere (those sheets have at most one text field, so the
/// keyboard rarely needs to coexist with the rest of the content) but
/// broke badly here once the Note field is focused — the numpad-sized
/// sheet plus a keyboard both wanting most of the screen clipped the
/// header under the status bar and pushed Save out of reach. This
/// builds its own modal instead, with `useSafeArea: true` (so the sheet
/// starts below the status bar instead of the route's default
/// `MediaQuery.removePadding(removeTop: true)`) and explicit
/// `viewInsets.bottom` padding around the scrollable content.
Future<Transaction?> showAddTransactionSheet(
  BuildContext context, {
  AddTransactionPrefill? prefill,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final AddTransactionCubit cubit = getIt<AddTransactionCubit>(param1: prefill)
    ..start();
  return showAppModalSheet<Transaction>(
    context,
    useSafeArea: true,
    builder: (BuildContext sheetContext) =>
        BlocProvider<AddTransactionCubit>.value(
          value: cubit,
          child: AddTransactionSheet(
            title: cubit.isEditing
                ? l10n.editTransactionTitle
                : l10n.addTransactionTitle,
          ),
        ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// Sheet chrome (grabber + title) plus body: type segment, amount,
/// category/fund chips, payer, date/receipt/note chips and the numpad.
/// Pops itself with the saved transaction once `AddTransactionCubit`
/// emits `saved`.
class AddTransactionSheet extends StatelessWidget {
  const AddTransactionSheet({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // Caps the sheet's own height (independent of `useSafeArea`, which
    // only keeps its top edge below the status bar) so it can never
    // grow to fill the entire screen even before the keyboard opens.
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space6,
          AppSpacing.space3,
          AppSpacing.space6,
          // The keyboard inset is applied by `showAppModalSheet`.
          AppSpacing.space6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSheetGrabber(),
            const SizedBox(height: AppSpacing.space3),
            Text(title, style: context.textStyles.title),
            const SizedBox(height: AppSpacing.space3),
            BlocConsumer<AddTransactionCubit, AddTransactionState>(
              listener: (BuildContext context, AddTransactionState state) {
                switch (state) {
                  case AddTransactionSaved(:final transaction):
                    AppHaptics.success();
                    Navigator.of(context).pop(transaction);
                  case AddTransactionEditing(errorCode: final errorCode?):
                    AppHaptics.error();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_errorMessage(l10n, errorCode)),
                        persist: false,
                      ),
                    );
                    // Clears the code right after showing it so the same
                    // failure (e.g. two over-balance attempts in a row)
                    // can trigger this listener again — it only reacts
                    // to a *change* in `errorCode`, and a code left in
                    // place would never re-fire for a repeat.
                    context.read<AddTransactionCubit>().clearError();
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
            ),
          ],
        ),
      ),
    );
  }
}

/// Maps a `FinanceFailure.code`/`AddTransactionEditing.errorCode`
/// (../bloc/add_transaction_state.dart) to a localized SnackBar message.
/// Anything not called out explicitly — `'unknown'`, `'timeout'`, or a
/// code this sheet doesn't otherwise expect — falls back to a generic
/// message rather than surfacing a raw code to the user.
String _errorMessage(AppLocalizations l10n, String code) => switch (code) {
  'insufficient_funds' => l10n.insufficientFunds,
  'fund_not_empty' => l10n.fundNotEmpty,
  'category_in_use' => l10n.categoryInUse,
  _ => l10n.genericError,
};

/// Whether [state]'s typed amount is more than [AddTransactionEditing.
/// fundBalance] on a Withdraw sheet (`cubit.isWithdrawal`) — guards Save
/// against the common case client-side; `submit` still re-checks against
/// the live balance server-side (`FinanceFailure('insufficient_funds')`)
/// since [AddTransactionEditing.fundBalance] is only a one-shot snapshot
/// from when the sheet opened (see `AddTransactionCubit._loadFundBalance`).
bool _exceedsFundBalance(
  AddTransactionCubit cubit,
  AddTransactionEditing state,
) {
  if (!cubit.isWithdrawal || state.fundBalance == null) return false;
  final int? amount = parseMoney(
    state.amountInput,
    currency: getIt<CurrentPartnership>().currency,
  );
  return amount != null && amount > state.fundBalance!;
}

class _AddTransactionForm extends StatefulWidget {
  const _AddTransactionForm({required this.state});

  final AddTransactionEditing state;

  @override
  State<_AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<_AddTransactionForm>
    with WidgetsBindingObserver {
  bool _noteExpanded = false;
  final GlobalKey _saveKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The on-screen keyboard opening (focusing the Note field, which is
  // `autofocus`) or closing resizes the viewport; keep Save in view
  // instead of leaving it scrolled out of reach. A post-frame callback
  // is needed because the new viewport size isn't laid out yet when
  // this fires.
  @override
  void didChangeMetrics() => _ensureSaveVisible();

  void _ensureSaveVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? saveContext = _saveKey.currentContext;
      if (mounted && saveContext != null) {
        unawaited(
          Scrollable.ensureVisible(
            saveContext,
            duration: const Duration(milliseconds: 200),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddTransactionCubit cubit = context.read<AddTransactionCubit>();
    final AddTransactionEditing state = widget.state;
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    final bool isFund = state.type == AddTransactionType.fund;
    final int? amount = parseMoney(state.amountInput, currency: currency);
    final bool canSave =
        amount != null &&
        amount > 0 &&
        (isFund ? state.fundId != null : state.categoryId != null) &&
        !state.submitting &&
        !_exceedsFundBalance(cubit, state);
    final bool showNote = _noteExpanded || state.note.isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
      children: [
        _FormTop(state: state, cubit: cubit, currency: currency),
        _ChipsRow(
          date: state.date,
          onDateChanged: cubit.selectDate,
          onReceiptTap: () => choosePhotoSource(
            context,
            (fromCamera) => cubit.addReceipt(fromCamera: fromCamera),
          ),
          noteExpanded: showNote,
          onNoteTap: () {
            setState(() => _noteExpanded = true);
            _ensureSaveVisible();
          },
        ),
        if (state.receipts.isNotEmpty)
          AttachmentGallery(
            attachments: state.receipts,
            fileFor: cubit.receiptFile,
            onAddPhoto: (fromCamera) =>
                cubit.addReceipt(fromCamera: fromCamera),
            onRemove: cubit.removeReceipt,
          ),
        if (showNote)
          NoteField(initialValue: state.note, onChanged: cubit.noteChanged),
        AppAmountNumpad(onKey: cubit.keyPressed),
        AppButton(
          key: _saveKey,
          label: l10n.save,
          variant: AppButtonVariant.finance,
          onPressed: canSave ? cubit.submit : null,
          loading: state.submitting,
          haptic: false,
        ),
      ],
    );
  }
}

/// Date / receipt / note chips row, split out of `_AddTransactionFormState
/// .build` to keep it short. The "Add receipt" chip opens the camera /
/// library chooser; attached receipts show as a gallery under the row.
class _ChipsRow extends StatelessWidget {
  const _ChipsRow({
    required this.date,
    required this.onDateChanged,
    required this.onReceiptTap,
    required this.noteExpanded,
    required this.onNoteTap,
  });

  final DateTime date;
  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback onReceiptTap;
  final bool noteExpanded;
  final VoidCallback onNoteTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.space2,
      runSpacing: AppSpacing.space2,
      children: [
        DateChip(date: date, onChanged: onDateChanged),
        AppChip(
          key: const Key('addReceiptChip'),
          label: l10n.addReceipt,
          icon: const Icon(Icons.attach_file, size: AppSizing.iconSmall),
          onTap: onReceiptTap,
        ),
        AppChip(label: l10n.note, selected: noteExpanded, onTap: onNoteTap),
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
    final bool exceedsBalance = _exceedsFundBalance(cubit, state);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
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
        if (cubit.isWithdrawal && state.fundBalance != null)
          Center(
            child: Text(
              l10n.availableBalance(
                formatMoney(state.fundBalance!, currency: currency),
              ),
              style: context.textStyles.caption.copyWith(
                color: exceedsBalance
                    ? context.colors.negative
                    : context.colors.textMuted,
              ),
            ),
          ),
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
            partnerName: state.partnerName ?? l10n.formerPartner,
            payer: state.payer,
            mePayer: cubit.mePayer,
            partnerPayer: cubit.partnerPayer,
            onChanged: cubit.selectPayer,
          ),
        if (state.type == AddTransactionType.expense)
          AppSplitSelector(
            myName: l10n.payerMe,
            partnerName: state.partnerName ?? l10n.formerPartner,
            amount: parseMoney(state.amountInput, currency: currency) ?? 0,
            currency: currency,
            paidBy: state.payer == Payer.shared
                ? SplitPayer.joint
                : state.payer == cubit.mePayer
                ? SplitPayer.me
                : SplitPayer.partner,
            myShareBps: state.myShareBps,
            onChanged: cubit.selectSplit,
          ),
      ],
    );
  }
}
