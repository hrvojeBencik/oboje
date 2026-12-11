import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/share/file_sharer.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_picker_row.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../data/export_transactions_service.dart';
import '../../domain/csv_exporter.dart';

/// Header share icon button on `SpendingOverviewScreen` that opens the CSV
/// export sheet (Plus-gated by `PlusFeature.overview`).
class OverviewExportButton extends StatelessWidget {
  const OverviewExportButton({super.key});

  Future<void> _onTap(BuildContext context) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final Rect? origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    if (!await requirePlus(context, PlusFeature.overview)) return;
    if (!context.mounted) return;
    await showExportTransactionsSheet(context, shareOrigin: origin);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      width: AppSizing.tapTarget,
      height: AppSizing.tapTarget,
      child: IconButton(
        key: const Key('overviewExportButton'),
        padding: EdgeInsets.zero,
        tooltip: l10n.exportTransactionsAction,
        icon: const Icon(Icons.ios_share_outlined),
        onPressed: () => _onTap(context),
      ),
    );
  }
}

/// Opens the "Export transactions" bottom sheet allowing the user to pick a
/// date range and export a CSV via the system share sheet.
Future<void> showExportTransactionsSheet(
  BuildContext context, {
  Rect? shareOrigin,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.exportTransactionsAction,
    child: ExportTransactionsSheet(shareOrigin: shareOrigin),
  );
}

/// Range selector for CSV export: This month, Last 3 months, This year,
/// Everything.
class ExportTransactionsSheet extends StatefulWidget {
  const ExportTransactionsSheet({super.key, this.shareOrigin});

  final Rect? shareOrigin;

  @override
  State<ExportTransactionsSheet> createState() =>
      _ExportTransactionsSheetState();
}

class _ExportTransactionsSheetState extends State<ExportTransactionsSheet> {
  ExportRange? _exporting;
  bool _failed = false;

  Future<void> _export(ExportRange range) async {
    if (_exporting != null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final NavigatorState navigator = Navigator.of(context);
    setState(() {
      _exporting = range;
      _failed = false;
    });

    final FileShareOutcome outcome = await getIt<ExportTransactionsService>()
        .export(
          range: range,
          labels: _labelsFrom(l10n),
          shareOrigin: widget.shareOrigin,
        );
    if (!mounted) return;
    if (outcome == FileShareOutcome.failed) {
      AppHaptics.error();
      // Inline: a SnackBar would show behind the open bottom sheet.
      setState(() {
        _exporting = null;
        _failed = true;
      });
      return;
    }
    if (outcome == FileShareOutcome.shared) {
      AppHaptics.success();
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(ExportRange, String)> options = <(ExportRange, String)>[
      (ExportRange.month, l10n.exportRangeThisMonth),
      (ExportRange.quarter, l10n.exportRangeLast3Months),
      (ExportRange.year, l10n.exportRangeThisYear),
      (ExportRange.all, l10n.exportRangeEverything),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_failed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space2),
            child: Text(
              l10n.exportFailed,
              key: const Key('exportError'),
              textAlign: TextAlign.center,
              style: context.textStyles.caption.copyWith(
                color: context.colors.negative,
              ),
            ),
          ),
        for (final (ExportRange range, String label) in options)
          AppPickerRow(
            key: Key('exportRange_${range.name}'),
            label: label,
            selected: false,
            trailing: _exporting == range ? null : Icons.chevron_right,
            leading: _exporting == range
                ? const SizedBox(
                    width: AppSizing.iconSmall,
                    height: AppSizing.iconSmall,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: () => _export(range),
          ),
      ],
    );
  }
}

CsvExportLabels _labelsFrom(AppLocalizations l10n) => CsvExportLabels(
  colDate: l10n.csvColDate,
  colType: l10n.csvColType,
  colCategory: l10n.csvColCategory,
  colNote: l10n.csvColNote,
  colAmount: l10n.csvColAmount,
  colCurrency: l10n.csvColCurrency,
  colPaidBy: l10n.csvColPaidBy,
  colFund: l10n.csvColFund,
  colReceipt: l10n.csvColReceipt,
  colWarrantyUntil: l10n.csvColWarrantyUntil,
  typeExpense: l10n.csvTypeExpense,
  typeIncome: l10n.csvTypeIncome,
  typeFundDeposit: l10n.csvTypeFundDeposit,
  typeFundWithdrawal: l10n.csvTypeFundWithdrawal,
  payerShared: l10n.payerShared,
  payerMe: l10n.payerMe,
  payerPartnerFallback: l10n.formerPartner,
  yes: l10n.csvYes,
  no: l10n.csvNo,
);
