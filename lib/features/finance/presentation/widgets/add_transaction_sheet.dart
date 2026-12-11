import '../../../../core/session/currency_scope.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../shared/widgets/app_flash_highlight.dart';
import '../../../attachments/presentation/widgets/add_photo_tile.dart';
import '../../../attachments/presentation/widgets/attachment_gallery.dart';
import '../../../thanks/domain/thanks_target.dart';
import '../../../thanks/presentation/widgets/thanks_target_button.dart';
import '../../domain/entities/category.dart';
import '../../../scan/domain/scan_fill.dart';
import '../../../scan/presentation/widgets/receipt_scan_banner.dart';
import '../../../scan/presentation/widgets/scan_receipt_button.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/monthly_budget.dart';
import '../bloc/add_transaction_cubit.dart';
import '../bloc/add_transaction_prefill.dart';
import '../bloc/add_transaction_state.dart';
import 'expense_amount_display.dart';
import 'transaction_chip_row.dart';
import 'transaction_title_field.dart';

/// The flash trigger for the date chip: the scan's serial when it filled the
/// date, otherwise 0 (no flash).
int _dateFlash(ScanFill? fill) => (fill?.date ?? false) ? fill!.serial : 0;

/// Opens the add/edit transaction screen. Resolves once it is dismissed,
/// with the saved `Transaction` if Save succeeded (used by
/// `PurchaseToExpenseBridge` (../../data/purchase_to_expense_bridge.dart)
/// to link it back onto the source list item), or `null` otherwise
/// (closed, or the transaction was deleted from the edit screen).
///
/// It is a full-height modal sheet rather than a pushed route: every
/// caller (quick-add menu, Finance, fund detail, activity rows, the
/// purchase bridge) already opens it over the current screen and awaits the
/// result, and the sheet keeps that context visible behind it. Swipe-to-
/// dismiss is off because a drag across the numpad would otherwise throw
/// away a typed amount; the close button is the way out.
Future<Transaction?> showAddTransactionSheet(
  BuildContext context, {
  AddTransactionPrefill? prefill,
  bool? initialScanFromCamera,
}) {
  final AddTransactionCubit cubit = getIt<AddTransactionCubit>(param1: prefill)
    ..start();
  return showAppModalSheet<Transaction>(
    context,
    useSafeArea: true,
    confirmDismiss: (BuildContext sheetContext) =>
        _confirmDiscard(sheetContext, cubit),
    builder: (BuildContext sheetContext) =>
        BlocProvider<AddTransactionCubit>.value(
          value: cubit,
          child: AddTransactionSheet(
            initialScanFromCamera: initialScanFromCamera,
          ),
        ),
  ).whenComplete(() => unawaited(cubit.close()));
}

/// The sheet's dismiss guard: true when nothing would be lost or the user
/// chose to discard.
Future<bool> _confirmDiscard(
  BuildContext context,
  AddTransactionCubit cubit,
) async {
  if (!cubit.isDirty) return true;
  final AppLocalizations l10n = AppLocalizations.of(context);
  final AddTransactionState state = cubit.state;
  final bool expense =
      state is AddTransactionEditing &&
      state.type == AddTransactionType.expense;
  return showAppConfirmDialog(
    context,
    title: expense ? l10n.discardExpenseTitle : l10n.discardEntryTitle,
    body: l10n.discardEntryBody,
    cancelLabel: l10n.keepEditingAction,
    confirmLabel: l10n.discardAction,
  );
}

/// Maps a `FinanceFailure.code`/`AddTransactionEditing.errorCode`
/// (../bloc/add_transaction_state.dart) to a localized inline message.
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

/// What the partner's push calls the expense: its note, else its category.
String? _thanksLabel(AddTransactionEditing state) {
  final String note = state.note.trim();
  if (note.isNotEmpty) return note;
  for (final Category c in state.categories) {
    if (c.id == state.categoryId) return c.name;
  }
  return null;
}

/// The amount-first add/edit transaction screen, top to bottom: a header
/// (close, type segment, delete when editing), the big amount with the
/// "What for?" line under it, the chip row, the app's own numpad and the
/// full-width save button. The system keyboard only opens for the title
/// field (which hides the numpad meanwhile), never for the amount. Pops
/// itself with the saved transaction once `AddTransactionCubit` emits
/// `saved`.
class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key, this.initialScanFromCamera});

  /// When non-null, immediately triggers a receipt scan from camera (`true`)
  /// or library (`false`) once the sheet has mounted and subscribed to errors.
  final bool? initialScanFromCamera;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final FocusNode _titleFocus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleFocus.addListener(_onFocusChanged);
    final bool? fromCamera = widget.initialScanFromCamera;
    if (fromCamera != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          context.read<AddTransactionCubit>().scanReceipt(
            fromCamera: fromCamera,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _titleFocus.removeListener(_onFocusChanged);
    _titleFocus.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  void _onState(BuildContext context, AddTransactionState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (state) {
      case AddTransactionSaved(:final transaction, :final receiptAttachFailed):
        AppHaptics.success();
        if (receiptAttachFailed) {
          ScaffoldMessenger.maybeOf(context)
              ?.showSnackBar(SnackBar(content: Text(l10n.receiptAttachFailed)));
        }
        Navigator.of(context).pop(transaction);
      case AddTransactionDeleted():
        AppHaptics.success();
        Navigator.of(context).pop();
      case AddTransactionEditing(errorCode: final errorCode?):
        AppHaptics.error();
        setState(() => _error = _errorMessage(l10n, errorCode));
        // Clears the code right after showing it so the same failure
        // (e.g. two over-balance attempts in a row) can trigger this
        // listener again — it only reacts to a *change* in `errorCode`.
        context.read<AddTransactionCubit>().clearError();
      case AddTransactionEditing():
        break;
    }
  }

  Future<void> _confirmDelete(AddTransactionCubit cubit) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteTransactionConfirmTitle,
      body: context.isSolo
          ? l10n.deleteConfirmBodySolo
          : l10n.deleteTransactionConfirmBody,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.deleteTransactionAction,
    );
    if (confirmed) unawaited(cubit.delete());
  }

  /// Opens the camera / library chooser and lets the cubit read the receipt.
  Future<void> _scanReceipt(AddTransactionCubit cubit) {
    _titleFocus.unfocus();
    return choosePhotoSource(
      context,
      (bool fromCamera) => cubit.scanReceipt(fromCamera: fromCamera),
      feature: PlusFeature.scan,
      title: AppLocalizations.of(context).scanReceiptAction,
    );
  }

  void _submit(AddTransactionCubit cubit) {
    setState(() => _error = null);
    unawaited(cubit.submit());
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.infinity,
      child: BlocConsumer<AddTransactionCubit, AddTransactionState>(
        listener: _onState,
        builder: (BuildContext context, AddTransactionState state) {
          if (state is! AddTransactionEditing) {
            return const Center(child: CircularProgressIndicator());
          }
          return _body(context, state);
        },
      ),
    );
  }

  Widget _body(BuildContext context, AddTransactionEditing state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AddTransactionCubit cubit = context.read<AddTransactionCubit>();
    final String currency = context.partnershipCurrency;
    final bool isFund = state.type == AddTransactionType.fund;
    final int? amount = parseMoney(state.amountInput, currency: currency);
    final bool exceeds = _exceedsFundBalance(cubit, state);
    final bool canSave =
        amount != null &&
        amount > 0 &&
        (isFund ? state.fundId != null : state.categoryId != null) &&
        !state.submitting &&
        !state.scanning &&
        !exceeds;
    final bool keyboardMode = _titleFocus.hasFocus;
    final String saveLabel = cubit.isEditing
        ? l10n.saveChanges
        : switch (state.type) {
            AddTransactionType.expense => l10n.addExpense,
            AddTransactionType.income => l10n.addIncome,
            AddTransactionType.fund =>
              cubit.isWithdrawal ? l10n.withdrawFromFund : l10n.addToFund,
          };
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool compact = MediaQuery.sizeOf(context).height < 700;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.space3),
          child: AppSheetGrabber(),
        ),
        _Header(
          state: state,
          cubit: cubit,
          onDelete: () => _confirmDelete(cubit),
        ),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.space2,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space6,
                  ),
                  child: Column(
                    children: [
                      AppFlashHighlight(
                        trigger: (state.scanFill?.amount ?? false)
                            ? state.scanFill!.serial
                            : 0,
                        child: ExpenseAmountDisplay(
                          amountInput: state.amountInput,
                          currency: currency,
                          onTap: _titleFocus.unfocus,
                        ),
                      ),
                      _BudgetPreviewLine(
                        preview: state.budgetPreview,
                        currency: currency,
                      ),
                      if (!cubit.isEditing &&
                          state.type == AddTransactionType.expense) ...[
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.space1,
                          ),
                          child: ScanReceiptButton(
                            scanning: state.scanning,
                            onPressed: () => unawaited(_scanReceipt(cubit)),
                          ),
                        ),
                        ReceiptScanBanner(fill: state.scanFill),
                      ],
                      TransactionTitleField(
                        initialValue: state.note,
                        onChanged: cubit.noteChanged,
                        focusNode: _titleFocus,
                      ),
                      if (cubit.isWithdrawal && state.fundBalance != null)
                        Text(
                          l10n.availableBalance(
                            formatMoney(state.fundBalance!, currency: currency),
                          ),
                          style: context.textStyles.caption.copyWith(
                            color: exceeds
                                ? context.colors.negative
                                : context.colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                TransactionChipRow(
                  state: state,
                  cubit: cubit,
                  currency: currency,
                  dateFlash: _dateFlash(state.scanFill),
                  onReceiptTap: () => choosePhotoSource(
                    context,
                    (fromCamera) => cubit.addReceipt(fromCamera: fromCamera),
                  ),
                ),
                if (cubit.canThankPartner)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space6,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ThanksTargetButton(
                        kind: ThanksKind.transaction,
                        targetId: cubit.prefill!.editing!.id,
                        label: _thanksLabel(state),
                      ),
                    ),
                  ),
                if (state.receipts.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space6,
                    ),
                    child: AttachmentGallery(
                      attachments: state.receipts,
                      fileFor: cubit.receiptFile,
                      onAddPhoto: (fromCamera) =>
                          cubit.addReceipt(fromCamera: fromCamera),
                      onRemove: cubit.removeReceipt,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.space6,
            AppSpacing.space2,
            AppSpacing.space6,
            keyboardMode
                ? AppSpacing.space4
                : (safeBottom > AppSpacing.space4
                      ? safeBottom
                      : AppSpacing.space4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space3,
            children: [
              if (_error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    key: const Key('transactionError'),
                    textAlign: TextAlign.center,
                    style: context.textStyles.caption.copyWith(
                      color: context.colors.negative,
                    ),
                  ),
                ),
              if (!keyboardMode)
                AppAmountNumpad(
                  onKey: (String key) {
                    if (_error != null) setState(() => _error = null);
                    cubit.keyPressed(key);
                  },
                  showDecimal: currencyDigits(currency) > 0,
                  keyHeight: compact
                      ? AppSizing.tapTarget + AppSpacing.space1
                      : AppAmountNumpad.defaultKeyHeight,
                ),
              AppButton(
                label: saveLabel,
                variant: AppButtonVariant.finance,
                onPressed: canSave ? () => _submit(cubit) : null,
                loading: state.submitting,
                haptic: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Close on the left, the type segment in the middle (locked when the type
/// is pinned, e.g. when editing or withdrawing), and delete on the right
/// in edit mode.
class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.cubit,
    required this.onDelete,
  });

  final AddTransactionEditing state;
  final AddTransactionCubit cubit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space2,
        AppSpacing.space3,
        AppSpacing.space2,
        AppSpacing.space2,
      ),
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          IconButton(
            key: const Key('closeTransactionButton'),
            tooltip: l10n.closeLabel,
            constraints: const BoxConstraints.tightFor(
              width: AppSizing.tapTarget,
              height: AppSizing.tapTarget,
            ),
            icon: Icon(Icons.close, color: c.text),
            onPressed: () async {
              final NavigatorState navigator = Navigator.of(context);
              if (await _confirmDiscard(context, cubit)) navigator.pop();
            },
          ),
          Expanded(
            child: IgnorePointer(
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
          ),
          if (cubit.isEditing)
            IconButton(
              key: const Key('deleteTransactionButton'),
              tooltip: l10n.deleteTransactionAction,
              constraints: const BoxConstraints.tightFor(
                width: AppSizing.tapTarget,
                height: AppSizing.tapTarget,
              ),
              icon: Icon(Icons.delete_outline, color: c.negative),
              onPressed: state.submitting ? null : onDelete,
            )
          else
            const SizedBox(width: AppSizing.tapTarget),
        ],
      ),
    );
  }
}

/// Live monthly budget line shown under the amount while entering or editing
/// an expense dated in the current calendar month.
class _BudgetPreviewLine extends StatelessWidget {
  const _BudgetPreviewLine({required this.preview, required this.currency});

  final MonthlyBudgetPreview? preview;
  final String currency;

  String _label(AppLocalizations l10n, MonthlyBudgetPreview p) {
    final String? category = p.categoryName;
    if (category != null) {
      return p.isOver
          ? l10n.categoryBudgetPreviewOver(
              category,
              formatMoney(p.overBy, currency: currency),
            )
          : p.hasTypedAmount
          ? l10n.categoryBudgetPreviewLeftAfter(
              category,
              formatMoney(p.remaining, currency: currency),
            )
          : l10n.categoryBudgetPreviewLeft(
              category,
              formatMoney(p.remaining, currency: currency),
            );
    }
    return p.isOver
        ? l10n.monthlyBudgetOverTheLimit(
            formatMoney(p.overBy, currency: currency),
          )
        : p.hasTypedAmount
        ? l10n.monthlyBudgetLeftAfterThis(
            formatMoney(p.remaining, currency: currency),
          )
        : l10n.monthlyBudgetLeftThisMonth(
            formatMoney(p.remaining, currency: currency),
          );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final MonthlyBudgetPreview? p = preview;

    return AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.durationFast),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: p == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space1),
              child: AppTabularText(
                _label(l10n, p),
                key: const Key('addTransactionBudgetPreview'),
                style: context.textStyles.caption.copyWith(
                  color: switch (p.tone) {
                    MonthlyBudgetTone.normal => c.textMuted,
                    MonthlyBudgetTone.warning => c.warning,
                    MonthlyBudgetTone.over => c.negative,
                  },
                ),
              ),
            ),
    );
  }
}
