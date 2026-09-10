import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_section_header.dart';

/// Finance tab. Shows shared expenses once Task 5/M1 land; for M0 it is a
/// header plus an empty-state placeholder.
@RoutePage()
class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(title: l10n.tabFinance),
              Expanded(
                child: AppEmptyState(
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  title: l10n.emptyFinanceTitle,
                  body: l10n.emptyFinanceBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
