import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';

/// Header action on `SpendingOverviewScreen` opening the Plus-gated receipt
/// archive. Kept in its own small widget so overview header merges stay tiny.
class OverviewReceiptsAction extends StatelessWidget {
  const OverviewReceiptsAction({super.key});

  Future<void> _onTap(BuildContext context) async {
    AppHaptics.tap();
    if (!await requirePlus(context, PlusFeature.receipts)) return;
    if (!context.mounted) return;
    unawaited(context.router.push(ReceiptsRoute(source: 'overview')));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      width: AppSizing.tapTarget,
      height: AppSizing.tapTarget,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          IconButton(
            key: const Key('overviewReceiptsButton'),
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
  }
}
