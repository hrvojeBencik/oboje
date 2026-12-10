import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/theme/theme.dart';
import '../../../attachments/presentation/widgets/add_photo_tile.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'add_transaction_sheet.dart';

/// Header action on the Money tab's Transactions segment: opens the Plus-gated
/// camera / library chooser and hands the receipt straight into
/// `AddTransactionSheet`. Hidden on the Funds segment.
class FinanceScanReceiptButton extends StatefulWidget {
  const FinanceScanReceiptButton({super.key});

  @override
  State<FinanceScanReceiptButton> createState() =>
      _FinanceScanReceiptButtonState();
}

class _FinanceScanReceiptButtonState extends State<FinanceScanReceiptButton> {
  bool _inFlight = false;

  Future<void> _onTap(BuildContext context) async {
    if (_inFlight) return;
    _inFlight = true;
    AppHaptics.tap();
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      await choosePhotoSource(
        context,
        (bool fromCamera) => showAddTransactionSheet(
          context,
          initialScanFromCamera: fromCamera,
        ),
        feature: PlusFeature.scan,
        title: l10n.scanReceiptAction,
      );
    } finally {
      _inFlight = false;
    }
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
                key: const Key('financeScanReceiptButton'),
                padding: EdgeInsets.zero,
                tooltip: l10n.scanReceiptAction,
                icon: const Icon(Icons.document_scanner_outlined),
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
