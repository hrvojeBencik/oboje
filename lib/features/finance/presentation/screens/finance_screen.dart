import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../../../receipts/presentation/widgets/finance_receipts_button.dart';
import '../bloc/finance_cubit.dart';
import '../widgets/finance_add_button.dart';
import '../widgets/finance_body.dart';
import '../widgets/goal_celebration_listener.dart';
import '../widgets/finance_scan_button.dart';

/// Finance tab: header with a segment-aware add action, month summary
/// and the Transactions/Funds segments, matching
/// `FinanceTransactions.dc.html` / `FinanceFunds.dc.html` /
/// `EmptyFinance.dc.html`.
@RoutePage()
class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FinanceCubit>(
      create: (_) => getIt<FinanceCubit>()..start(),
      child: const GoalCelebrationListener(child: _FinanceScaffold()),
    );
  }
}

class _FinanceScaffold extends StatelessWidget {
  const _FinanceScaffold();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppLargeTitleScrollView(
        title: l10n.financeTitle,
        actions: const [
          FinanceReceiptsButton(),
          FinanceScanReceiptButton(),
          FinanceAddButton(),
        ],
        slivers: const [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space4,
            ),
            sliver: FinanceBody(),
          ),
        ],
      ),
    );
  }
}
