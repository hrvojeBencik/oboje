import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/finance_cubit.dart';
import '../widgets/finance_add_button.dart';
import '../widgets/finance_body.dart';

/// Finance tab: header with a segment-aware add action, month summary,
/// settle-up line, and the Transactions/Funds segments, matching
/// `FinanceTransactions.dc.html` / `FinanceFunds.dc.html` /
/// `EmptyFinance.dc.html`.
@RoutePage()
class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FinanceCubit>(
      create: (_) => getIt<FinanceCubit>()..start(),
      child: const _FinanceScaffold(),
    );
  }
}

class _FinanceScaffold extends StatelessWidget {
  const _FinanceScaffold();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.financeTitle,
                      style: context.textStyles.title,
                    ),
                  ),
                  const FinanceAddButton(),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              const Expanded(child: FinanceBody()),
            ],
          ),
        ),
      ),
    );
  }
}
