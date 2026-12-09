import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart'
    show CategoryKind, Frequency, Payer;
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_picker_row.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../bloc/add_transaction_cubit.dart';
import '../bloc/add_transaction_state.dart';
import 'category_monogram.dart';
import 'fund_emoji.dart';

// The small pickers behind the chips of the add/edit transaction screen.
// Each is a bottom sheet listing the options; choosing one applies it
// through the cubit and closes the sheet.

/// Whether [a] and [b] fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) => isSameCalendarDay(a, b);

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
            AppPickerRow(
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
            AppPickerRow(
              leading: FundGlyph(icon: fund.icon, size: AppSizing.icon),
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
            AppPickerRow(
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

Future<void> showDatePickerSheet(
  BuildContext context,
  AddTransactionCubit cubit,
  DateTime current,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final DateTime now = DateTime.now();
  final DateTime yesterday = addCalendarDays(now, -1);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.chipDateTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppPickerRow(
            label: l10n.today,
            selected: isSameDay(current, now),
            onTap: () {
              cubit.selectDate(now);
              Navigator.of(sheetContext).pop();
            },
          ),
          AppPickerRow(
            label: l10n.chipDateYesterday,
            selected: isSameDay(current, yesterday),
            onTap: () {
              cubit.selectDate(yesterday);
              Navigator.of(sheetContext).pop();
            },
          ),
          AppPickerRow(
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

Future<void> showRepeatPicker(
  BuildContext context,
  AddTransactionCubit cubit,
  Frequency? current,
) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final List<(Frequency?, String)> options = [
    (null, l10n.repeatNever),
    (Frequency.weekly, l10n.repeatWeekly),
    (Frequency.monthly, l10n.repeatMonthly),
    (Frequency.yearly, l10n.repeatYearly),
  ];
  return AppBottomSheet.show<void>(
    context,
    title: l10n.repeat,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (Frequency?, String) option in options)
            AppPickerRow(
              key: Key('repeatOption_${option.$1?.name ?? 'never'}'),
              label: option.$2,
              selected: option.$1 == current,
              onTap: () {
                cubit.selectRepeat(option.$1);
                Navigator.of(sheetContext).pop();
              },
            ),
        ],
      ),
    ),
  );
}
