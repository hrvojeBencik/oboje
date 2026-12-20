import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/receipt_entry.dart';
import 'warranty_row.dart';

/// Top strip on `ReceiptsScreen`: warranties ending within 60 days first
/// (up to 3), followed by the "All warranties (n)" row that opens the full
/// list. Hidden when no expense has a warranty.
class WarrantiesStrip extends StatelessWidget {
  const WarrantiesStrip({
    super.key,
    required this.expiringSoon,
    required this.totalCount,
    required this.today,
    required this.currency,
    required this.onTapWarranty,
    required this.onOpenAll,
  });

  final List<WarrantyEntry> expiringSoon;
  final int totalCount;
  final DateTime today;
  final String currency;
  final ValueChanged<WarrantyEntry> onTapWarranty;
  final VoidCallback onOpenAll;

  static const int _maxPreview = 3;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<WarrantyEntry> preview = expiringSoon.take(_maxPreview).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.space2,
      children: [
        AppSectionHeader(title: l10n.warrantiesTitle),
        AppCard(
          key: const Key('warrantiesStripCard'),
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final WarrantyEntry item in preview)
                WarrantyRow(
                  key: Key('warrantyStrip_${item.transaction.id}'),
                  entry: item,
                  today: today,
                  currency: currency,
                  onTap: () => onTapWarranty(item),
                ),
              _AllWarrantiesTrigger(count: totalCount, onTap: onOpenAll),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllWarrantiesTrigger extends StatelessWidget {
  const _AllWarrantiesTrigger({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return AppPressable(
      key: const Key('allWarrantiesRow'),
      onTap: () {
        AppHaptics.tap();
        onTap();
      },
      pressedScale: 0.99,
      builder: (BuildContext context, AppPressState _) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        child: Row(
          spacing: AppSpacing.space3,
          children: [
            AppListTileIcon(
              icon: Icons.verified_user_outlined,
              background: c.accentSoft,
              foreground: c.accentText,
            ),
            Expanded(
              child: Text(
                l10n.allWarrantiesRow(count),
                style: context.textStyles.label,
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: AppSizing.iconSmall,
              color: c.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
