import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show CategoryKind, Payer;
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_split_selector.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../bloc/add_transaction_cubit.dart';
import '../bloc/add_transaction_state.dart';
import 'category_monogram.dart';
import 'finance_icon_picker.dart';

// The small pickers behind the chips of the add/edit transaction screen.
// Each is a bottom sheet listing the options; choosing one applies it
// through the cubit and closes the sheet.

/// Whether [a] and [b] fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

Future<void> showCategoryPicker(
  BuildContext context,
  AddTransactionCubit cubit,
  AddTransactionEditing state,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final CategoryKind kind = state.type == AddTransactionType.income
      ? CategoryKind.income
      : CategoryKind.expense;
  final List<Category> visible = [
    for (final Category c in state.categories)
      if (c.kind == kind && !c.isSystem) c,
  ];
  return AppBottomSheet.show<void>(
    context,
    title: l10n.chipCategoryTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final Category category in visible)
            _PickerRow(
              leading: CategoryMonogram(name: category.name),
              label: category.name,
              selected: category.id == state.categoryId,
              onTap: () {
                cubit.selectCategory(category.id);
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> showFundPicker(
  BuildContext context,
  AddTransactionCubit cubit,
  AddTransactionEditing state,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.chipFundTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final Fund fund in state.funds)
            _PickerRow(
              leading: Icon(financeIconFor(fund.icon), size: AppSizing.icon),
              label: fund.name,
              selected: fund.id == state.fundId,
              onTap: () {
                cubit.selectFund(fund.id);
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> showPaidByPicker(
  BuildContext context,
  AddTransactionCubit cubit,
  AddTransactionEditing state,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<(Payer, String)> options = [
    (cubit.mePayer, l10n.payerMe),
    (cubit.partnerPayer, state.partnerName ?? l10n.formerPartner),
    (Payer.shared, l10n.payerShared),
  ];
  return AppBottomSheet.show<void>(
    context,
    title: l10n.chipPaidByTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (Payer, String) option in options)
            _PickerRow(
              label: option.$2,
              selected: option.$1 == state.payer,
              onTap: () {
                cubit.selectPayer(option.$1);
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    ),
  );
}

/// The split picker keeps the existing `AppSplitSelector` (options, custom
/// slider, result line) and follows the cubit live, since its custom slider
/// changes the value repeatedly while the sheet stays open.
Future<void> showSplitPicker(
  BuildContext context,
  AddTransactionCubit cubit,
  String currency,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.chipSplitTitle,
    child: BlocProvider<AddTransactionCubit>.value(
      value: cubit,
      child: Builder(
        builder: (BuildContext sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.space4,
          children: [
            BlocBuilder<AddTransactionCubit, AddTransactionState>(
              builder: (BuildContext context, AddTransactionState s) {
                if (s is! AddTransactionEditing) return const SizedBox();
                return AppSplitSelector(
                  myName: l10n.payerMe,
                  partnerName: s.partnerName ?? l10n.formerPartner,
                  amount: parseMoney(s.amountInput, currency: currency) ?? 0,
                  currency: currency,
                  paidBy: s.payer == Payer.shared
                      ? SplitPayer.joint
                      : s.payer == cubit.mePayer
                      ? SplitPayer.me
                      : SplitPayer.partner,
                  myShareBps: s.myShareBps,
                  onChanged: cubit.selectSplit,
                );
              },
            ),
            AppButton(
              label: l10n.chipDone,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showDatePickerSheet(
  BuildContext context,
  AddTransactionCubit cubit,
  DateTime current,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final DateTime now = DateTime.now();
  return AppBottomSheet.show<void>(
    context,
    title: l10n.chipDateTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PickerRow(
            label: l10n.today,
            selected: isSameDay(current, now),
            onTap: () {
              cubit.selectDate(now);
              Navigator.of(sheetContext).pop();
            },
          ),
          _PickerRow(
            label: l10n.chipDateYesterday,
            selected: isSameDay(current, now.subtract(const Duration(days: 1))),
            onTap: () {
              cubit.selectDate(now.subtract(const Duration(days: 1)));
              Navigator.of(sheetContext).pop();
            },
          ),
          _PickerRow(
            key: const Key('pickDateRow'),
            label: l10n.chipDatePick,
            selected: false,
            trailing: Icons.chevron_right,
            onTap: () async {
              final DateTime earliest = DateTime(now.year - 1);
              final DateTime? picked = await showDatePicker(
                context: sheetContext,
                initialDate: current,
                firstDate: current.isBefore(earliest) ? current : earliest,
                lastDate: DateTime(now.year + 5),
              );
              if (picked == null) return;
              AppHaptics.selection();
              cubit.selectDate(picked);
              if (sheetContext.mounted) Navigator.of(sheetContext).pop();
            },
          ),
        ],
      ),
    ),
  );
}

/// One option of a picker: optional [leading], the [label], and a check when
/// [selected] (or a [trailing] icon). At least `tap-target` high.
class _PickerRow extends StatelessWidget {
  const _PickerRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        builder: (BuildContext context, AppPressState state) => Container(
          constraints: const BoxConstraints(minHeight: AppSizing.field),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppSpacing.space3),
              ],
              Expanded(child: Text(label, style: context.textStyles.label)),
              if (selected)
                Icon(Icons.check, size: AppSizing.icon, color: c.accentText)
              else if (trailing != null)
                Icon(trailing, size: AppSizing.icon, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
