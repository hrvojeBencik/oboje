import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_large_title_header.dart';
import '../../../receipts/presentation/widgets/overview_receipts_action.dart';
import '../bloc/spending_overview_cubit.dart';
import '../widgets/spending_overview_view.dart';

/// One month's spending: total, categories, who paid and the daily rhythm.
/// Reached from the "Spending overview" card on the Money tab, which passes
/// the month it is showing as [initialMonth].
@RoutePage()
class SpendingOverviewScreen extends StatelessWidget {
  const SpendingOverviewScreen({super.key, this.initialMonth});

  final DateTime? initialMonth;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider<SpendingOverviewCubit>(
      create: (_) =>
          getIt<SpendingOverviewCubit>()..start(initialMonth: initialMonth),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppLargeTitleHeader(
                  title: l10n.overviewTitle,
                  backLabel: l10n.tabFinance,
                  actions: const [OverviewReceiptsAction()],
                  titleInset: 0,
                ),
                const SizedBox(height: AppSpacing.space2),
                const Expanded(child: SpendingOverviewView()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
