import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import '../bloc/edit_monthly_budget_cubit.dart';
import 'expense_amount_display.dart';

/// Opens the bottom sheet to set, edit or remove the couple's monthly
/// spending limit.
Future<void> showMonthlyBudgetSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.monthlyBudgetSheetTitle,
    child: BlocProvider<EditMonthlyBudgetCubit>(
      create: (_) => getIt<EditMonthlyBudgetCubit>(),
      child: const MonthlyBudgetSheet(),
    ),
  );
}

/// Amount-numpad editor for the couple's monthly spending limit: live
/// formatted amount, optional inline error (offline / server failure),
/// numpad, Save button and (when a limit exists) Remove limit.
class MonthlyBudgetSheet extends StatelessWidget {
  const MonthlyBudgetSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = context.partnershipCurrency;
    final bool compact = MediaQuery.sizeOf(context).height < 700;

    return BlocConsumer<EditMonthlyBudgetCubit, EditMonthlyBudgetState>(
      listenWhen: (EditMonthlyBudgetState prev, EditMonthlyBudgetState next) =>
          (next.done && !prev.done) ||
          (next.errorCode != null && next.errorCode != prev.errorCode),
      listener: (BuildContext context, EditMonthlyBudgetState state) {
        if (state.done) {
          AppHaptics.success();
          Navigator.of(context).pop();
        } else if (state.errorCode != null) {
          AppHaptics.error();
        }
      },
      builder: (BuildContext context, EditMonthlyBudgetState state) {
        final EditMonthlyBudgetCubit cubit = context
            .read<EditMonthlyBudgetCubit>();
        final String? errorMessage = switch (state.errorCode) {
          'offline' => l10n.monthlyBudgetOffline,
          null => null,
          _ => l10n.genericError,
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.space3,
          children: [
            ExpenseAmountDisplay(
              amountInput: state.amountInput,
              currency: currency,
            ),
            if (errorMessage != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  errorMessage,
                  key: const Key('monthlyBudgetError'),
                  textAlign: TextAlign.center,
                  style: context.textStyles.caption.copyWith(
                    color: context.colors.negative,
                  ),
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
              key: const Key('monthlyBudgetSaveButton'),
              label: l10n.save,
              variant: AppButtonVariant.finance,
              loading: state.saving,
              haptic: false,
              onPressed: cubit.canSave ? cubit.save : null,
            ),
            if (state.hasExistingLimit)
              AppButton(
                key: const Key('monthlyBudgetRemoveButton'),
                label: l10n.monthlyBudgetRemove,
                variant: AppButtonVariant.ghost,
                loading: state.removing,
                haptic: false,
                onPressed: state.isBusy ? null : cubit.remove,
              ),
            _CategoryBudgetsLink(
              onTap: () {
                final RoutingController? controller = context
                    .findAncestorWidgetOfExactType<RouterScope>()
                    ?.controller;
                Navigator.of(context).pop();
                if (controller is StackRouter) {
                  unawaited(controller.push(const CategoriesRoute()));
                }
              },
            ),
          ],
        );
      },
    );
  }
}

class _CategoryBudgetsLink extends StatelessWidget {
  const _CategoryBudgetsLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 1, thickness: 1, color: c.line),
        AppPressable(
          key: const Key('monthlyBudgetCategoryLink'),
          onTap: () {
            AppHaptics.tap();
            onTap();
          },
          builder: (BuildContext context, AppPressState _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
            child: Row(
              spacing: AppSpacing.space2,
              children: [
                Icon(
                  Icons.tune_outlined,
                  size: AppSizing.iconSmall,
                  color: c.textMuted,
                ),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).categoryBudgetsTitle,
                    style: context.textStyles.label,
                  ),
                ),
                const PlusBadge(),
                Icon(
                  Icons.chevron_right,
                  size: AppSizing.iconSmall,
                  color: c.textMuted,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
