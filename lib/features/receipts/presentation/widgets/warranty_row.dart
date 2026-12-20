import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/entities/receipt_entry.dart';
import '../../domain/warranty_presets.dart';

/// One row representing an expense's warranty, used in both `WarrantiesStrip`
/// and `AllWarrantiesSheet`. Expired warranties render dimmed at the bottom.
class WarrantyRow extends StatelessWidget {
  const WarrantyRow({
    super.key,
    required this.entry,
    required this.today,
    required this.currency,
    required this.onTap,
    this.showDivider = true,
  });

  final WarrantyEntry entry;
  final DateTime today;
  final String currency;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final int days = warrantyDaysLeft(entry.warrantyUntil, today);
    final bool expired = days < 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: expired ? 0.55 : 1,
          child: AppPressable(
            onTap: () {
              AppHaptics.tap();
              onTap();
            },
            pressedScale: 0.99,
            builder: (BuildContext context, AppPressState _) =>
                _WarrantyRowContent(
                  entry: entry,
                  days: days,
                  currency: currency,
                ),
          ),
        ),
        if (showDivider) Divider(height: 1, thickness: 1, color: c.line),
      ],
    );
  }
}

String _timeLeft(AppLocalizations l10n, int days) {
  final left = warrantyTimeLeft(days);
  return switch (left.unit) {
    WarrantyLeftUnit.days => l10n.warrantyDaysLeft(left.count),
    WarrantyLeftUnit.months => l10n.warrantyMonthsLeft(left.count),
    WarrantyLeftUnit.years => l10n.warrantyYearsLeft(left.count),
  };
}

class _WarrantyRowContent extends StatelessWidget {
  const _WarrantyRowContent({
    required this.entry,
    required this.days,
    required this.currency,
  });

  final WarrantyEntry entry;
  final int days;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String locale = Localizations.localeOf(context).languageCode;
    final String dateText = DateFormat(
      'd MMM yyyy',
      locale,
    ).format(entry.warrantyUntil);
    final String status = days < 0
        ? l10n.warrantyExpired
        : days == 0
        ? l10n.warrantyEndsToday
        : _timeLeft(l10n, days);
    final Color statusColor = days < 0
        ? c.textMuted
        : days <= 30
        ? c.warning
        : days <= kWarrantyExpiringSoonDays
        ? c.accentText
        : c.textMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space3,
      ),
      child: Row(
        spacing: AppSpacing.space3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  entry.displayTitle(fallback: l10n.typeExpense),
                  style: context.textStyles.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${l10n.warrantyUntil(dateText)} · '
                  '${formatMoney(entry.transaction.amount, currency: currency)}',
                  style: context.textStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppTabularText(
            status,
            style: context.textStyles.caption.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: AppSizing.iconSmall,
            color: c.textMuted,
          ),
        ],
      ),
    );
  }
}
