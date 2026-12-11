import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/category.dart';
import '../bloc/edit_category_budget_cubit.dart';
import 'expense_amount_display.dart';

/// Opens the bottom sheet to set, edit or remove [category]'s monthly budget.
Future<void> showCategoryBudgetSheet(
  BuildContext context, {
  required Category category,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.categoryBudgetSheetTitle(category.name),
    child: BlocProvider<EditCategoryBudgetCubit>(
      create: (_) => getIt<EditCategoryBudgetCubit>(param1: category),
      child: const CategoryBudgetSheet(),
    ),
  );
}

/// Amount-numpad editor for a single category's monthly budget, matching
/// [MonthlyBudgetSheet].
class CategoryBudgetSheet extends StatelessWidget {
  const CategoryBudgetSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditCategoryBudgetCubit, EditCategoryBudgetState>(
      listenWhen: (
        EditCategoryBudgetState prev,
        EditCategoryBudgetState next,
      ) => (next.done && !prev.done) || (next.failed && !prev.failed),
      listener: (BuildContext context, EditCategoryBudgetState state) {
        if (state.done) {
          AppHaptics.success();
          Navigator.of(context).pop();
        } else if (state.failed) {
          AppHaptics.error();
        }
      },
      builder: (BuildContext context, EditCategoryBudgetState state) =>
          _CategoryBudgetForm(state: state),
    );
  }
}

class _CategoryBudgetForm extends StatelessWidget {
  const _CategoryBudgetForm({required this.state});

  final EditCategoryBudgetState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EditCategoryBudgetCubit cubit = context
        .read<EditCategoryBudgetCubit>();
    final String currency = context.partnershipCurrency;
    final bool compact = MediaQuery.sizeOf(context).height < 700;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space3,
      children: [
        ExpenseAmountDisplay(
          amountInput: state.amountInput,
          currency: currency,
        ),
        if (state.failed)
          Text(
            l10n.genericError,
            key: const Key('categoryBudgetError'),
            textAlign: TextAlign.center,
            style: context.textStyles.caption.copyWith(
              color: context.colors.negative,
            ),
          ),
        AppAmountNumpad(
          onKey: cubit.keyPressed,
          showDecimal: currencyDigits(currency) > 0,
          keyHeight: compact
              ? AppSizing.tapTarget + AppSpacing.space1
              : AppAmountNumpad.defaultKeyHeight,
        ),
        AppButton(
          key: const Key('categoryBudgetSaveButton'),
          label: l10n.save,
          variant: AppButtonVariant.finance,
          loading: state.saving,
          haptic: false,
          onPressed: cubit.canSave ? cubit.save : null,
        ),
        if (state.hasExistingLimit)
          AppButton(
            key: const Key('categoryBudgetRemoveButton'),
            label: l10n.categoryBudgetRemove,
            variant: AppButtonVariant.ghost,
            loading: state.removing,
            haptic: false,
            onPressed: state.isBusy ? null : cubit.remove,
          ),
      ],
    );
  }
}
