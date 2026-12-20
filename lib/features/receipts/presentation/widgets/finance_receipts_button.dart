import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../finance/presentation/bloc/finance_cubit.dart';
import '../../../finance/presentation/bloc/finance_state.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';

/// Header action on the Money tab's Transactions segment: opens the
/// Plus-gated receipt archive (`ReceiptsRoute`). Hidden on the Funds segment.
class FinanceReceiptsButton extends StatelessWidget {
  const FinanceReceiptsButton({super.key});

  Future<void> _onTap(BuildContext context) async {
    AppHaptics.tap();
    if (!await requirePlus(context, PlusFeature.receipts)) return;
    if (!context.mounted) return;
    unawaited(context.router.push(ReceiptsRoute(source: 'money')));
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FinanceCubit, FinanceState, FinanceSegment?>(
      selector: (FinanceState state) =>
          state is FinanceLoaded ? state.segment : null,
      builder: (BuildContext context, FinanceSegment? segment) {
        if (segment != FinanceSegment.transactions) {
          return const SizedBox.shrink();
        }
        final AppLocalizations l10n = AppLocalizations.of(context);
        return SizedBox(
          width: AppSizing.tapTarget,
          height: AppSizing.tapTarget,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              IconButton(
                key: const Key('financeReceiptsButton'),
                padding: EdgeInsets.zero,
                tooltip: l10n.receiptsTitle,
                icon: const Icon(Icons.receipt_long_outlined),
                onPressed: () => unawaited(_onTap(context)),
              ),
              const Positioned(
                right: 5,
                top: 5,
                child: IgnorePointer(child: PlusBadge.mark()),
              ),
            ],
          ),
        );
      },
    );
  }
}
