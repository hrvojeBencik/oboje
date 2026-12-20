import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import 'warranty_picker_sheet.dart';

/// Plus-gated warranty chip for the add/edit expense sheet's chip row.
/// Shows "Warranty" when unset or "Warranty until 12 Dec 2028" when set.
class WarrantyChip extends StatefulWidget {
  const WarrantyChip({
    super.key,
    required this.expenseDate,
    required this.warrantyUntil,
    required this.onSelected,
  });

  final DateTime expenseDate;
  final DateTime? warrantyUntil;
  final WarrantySelected onSelected;

  @override
  State<WarrantyChip> createState() => _WarrantyChipState();
}

class _WarrantyChipState extends State<WarrantyChip> {
  @override
  void didUpdateWidget(WarrantyChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The chip grows to "Warranty until 12 Dec 2028": scroll the row so the
    // wider chip is not cut off at the right edge.
    if (widget.warrantyUntil != null &&
        widget.warrantyUntil != oldWidget.warrantyUntil) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          Scrollable.ensureVisible(
            context,
            duration: AppMotion.durationBase,
            curve: AppMotion.easeStandard,
          ),
        );
      });
    }
  }

  Future<void> _onTap(BuildContext context) async {
    if (!await requirePlus(context, PlusFeature.receipts)) return;
    if (!context.mounted) return;
    await showWarrantyPickerSheet(
      context,
      expenseDate: widget.expenseDate,
      current: widget.warrantyUntil,
      onSelected: widget.onSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).languageCode;
    final DateTime? warrantyUntil = widget.warrantyUntil;
    final String label = warrantyUntil == null
        ? l10n.warrantyChip
        : l10n.warrantyUntil(
            DateFormat('d MMM yyyy', locale).format(warrantyUntil),
          );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.space1,
      children: [
        AppChip(
          key: const Key('warrantyChip'),
          icon: const Icon(Icons.verified_user_outlined),
          label: label,
          selected: warrantyUntil != null,
          onTap: () => unawaited(_onTap(context)),
        ),
        const PlusBadge(),
      ],
    );
  }
}
