import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/entities/fund.dart';
import '../bloc/finance_state.dart';
import 'fund_card.dart';
import 'fund_form_sheet.dart';
import '../../../../core/util/locale_case.dart';

/// The Funds segment: one [FundCard] per fund, or a simple empty state
/// with a "New fund" action when there are none yet.
class FinanceFundsView extends StatelessWidget {
  const FinanceFundsView({
    super.key,
    required this.state,
    required this.currency,
  });

  final FinanceLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.funds.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: AppEmptyState(
          myInitial: _initial(state.myName),
          partnerInitial: _initial(state.partnerName),
          title: l10n.emptyFundsTitle,
          body: context.isSolo ? l10n.emptyFundsBodySolo : l10n.emptyFundsBody,
          actionLabel: l10n.newFund,
          onAction: () => showFundFormSheet(context),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      sliver: SliverList.separated(
        itemCount: state.funds.length,
        separatorBuilder: (BuildContext _, int _) =>
            const SizedBox(height: AppSpacing.space4),
        itemBuilder: (BuildContext context, int i) {
          final Fund fund = state.funds[i];
          return FundCard(
            fund: fund,
            currency: currency,
            onTap: () => context.router.push(FundDetailRoute(fundId: fund.id)),
          );
        },
      ),
    );
  }
}

String? _initial(String? name) =>
    name == null || name.isEmpty ? null : upperCase(name.characters.first);
