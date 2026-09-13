import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/fund.dart';
import '../../domain/finance_failure.dart';
import '../bloc/fund_detail_cubit.dart';
import 'fund_form_sheet.dart';

/// `FundDetailHeader`'s overflow menu: Edit (`FundFormSheet`) / Delete,
/// the latter refused with a SnackBar when the balance isn't zero
/// (`FinanceFailure('fund_not_empty')`) or a recurring rule still
/// references the fund (`FinanceFailure('fund_in_use')`). Mirrors
/// `ListDetailMenu`
/// (../../../lists/presentation/widgets/list_detail_menu.dart).
class FundDetailMenu extends StatelessWidget {
  const FundDetailMenu({super.key, required this.fund});

  final Fund fund;

  Future<void> _delete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FundDetailCubit cubit = context.read<FundDetailCubit>();
    try {
      await cubit.deleteFund();
      if (context.mounted) unawaited(context.router.maybePop());
    } on FinanceFailure catch (e) {
      if (!context.mounted) return;
      final String message = switch (e.code) {
        'fund_not_empty' => l10n.fundNotEmpty,
        'fund_in_use' => l10n.fundInUse,
        _ => l10n.genericError,
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary),
      onSelected: (String value) {
        if (value == 'edit') unawaited(showFundFormSheet(context, fund: fund));
        if (value == 'delete') unawaited(_delete(context));
      },
      itemBuilder: (BuildContext _) => [
        PopupMenuItem(value: 'edit', child: Text(l10n.editFund)),
        PopupMenuItem(
          value: 'delete',
          child: Text(
            l10n.deleteFund,
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
      ],
    );
  }
}
