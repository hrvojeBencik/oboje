import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/receipt_entry.dart';
import 'warranty_row.dart';

/// Opens the "All warranties" sheet: active warranties sorted by end date
/// with days left, and expired ones greyed out at the bottom. Returns the
/// tapped [WarrantyEntry] so the caller can open its expense edit sheet.
Future<WarrantyEntry?> showAllWarrantiesSheet(
  BuildContext context, {
  required List<WarrantyEntry> active,
  required List<WarrantyEntry> expired,
  required DateTime today,
  required String currency,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<WarrantyEntry>(
    context,
    title: l10n.allWarrantiesTitle,
    child: AllWarrantiesSheetContent(
      active: active,
      expired: expired,
      today: today,
      currency: currency,
      onSelect: (WarrantyEntry entry) => Navigator.of(context).pop(entry),
    ),
  );
}

/// Scrollable body of the "All warranties" sheet, split out for clean
/// widget testing and to stay within the line budget.
class AllWarrantiesSheetContent extends StatelessWidget {
  const AllWarrantiesSheetContent({
    super.key,
    required this.active,
    required this.expired,
    required this.today,
    required this.currency,
    required this.onSelect,
  });

  final List<WarrantyEntry> active;
  final List<WarrantyEntry> expired;
  final DateTime today;
  final String currency;
  final ValueChanged<WarrantyEntry> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.space3,
          children: [
            if (active.isNotEmpty) ...[
              AppSectionHeader(title: l10n.warrantiesActiveSection),
              _WarrantyCardList(
                entries: active,
                today: today,
                currency: currency,
                onSelect: onSelect,
              ),
            ],
            if (expired.isNotEmpty) ...[
              AppSectionHeader(title: l10n.warrantiesExpiredSection),
              _WarrantyCardList(
                entries: expired,
                today: today,
                currency: currency,
                onSelect: onSelect,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WarrantyCardList extends StatelessWidget {
  const _WarrantyCardList({
    required this.entries,
    required this.today,
    required this.currency,
    required this.onSelect,
  });

  final List<WarrantyEntry> entries;
  final DateTime today;
  final String currency;
  final ValueChanged<WarrantyEntry> onSelect;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < entries.length; i++)
            WarrantyRow(
              key: Key('allWarranty_${entries[i].transaction.id}'),
              entry: entries[i],
              today: today,
              currency: currency,
              showDivider: i < entries.length - 1,
              onTap: () => onSelect(entries[i]),
            ),
        ],
      ),
    );
  }
}
