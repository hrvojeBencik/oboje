import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/receipt_entry.dart';

/// Bottom metadata bar inside `AttachmentViewer` when a receipt is opened from
/// the archive: shows title, amount, date, category (and warranty if set),
/// plus an "Open expense" button.
class ReceiptViewerBottomBar extends StatelessWidget {
  const ReceiptViewerBottomBar({
    super.key,
    required this.entry,
    required this.currency,
    required this.onOpenExpense,
  });

  final ReceiptEntry entry;
  final String currency;
  final VoidCallback onOpenExpense;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const AppColorTokens dark = AppColorTokens.dark;
    final String locale = Localizations.localeOf(context).languageCode;
    final String dateText = DateFormat(
      'd MMM yyyy',
      locale,
    ).format(entry.transaction.occurredOn);
    final String subtitle = <String>[
      dateText,
      if (entry.category != null) entry.category!.name,
    ].join(' · ');
    final DateTime? warranty = entry.transaction.warrantyUntil;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space3,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.space3,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.space1,
                  children: [
                    Text(
                      entry.displayTitle(fallback: l10n.typeExpense),
                      style: context.textStyles.title.copyWith(
                        color: dark.text,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: context.textStyles.caption.copyWith(
                        color: dark.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (warranty != null)
                      Text(
                        l10n.warrantyUntil(
                          DateFormat('d MMM yyyy', locale).format(warranty),
                        ),
                        style: context.textStyles.caption.copyWith(
                          color: dark.accentText,
                        ),
                      ),
                  ],
                ),
              ),
              AppTabularText(
                formatMoney(entry.transaction.amount, currency: currency),
                style: context.textStyles.title.copyWith(color: dark.text),
              ),
            ],
          ),
          AppButton(
            key: const Key('receiptViewerOpenExpense'),
            label: l10n.receiptsOpenExpense,
            variant: AppButtonVariant.finance,
            onPressed: onOpenExpense,
          ),
        ],
      ),
    );
  }
}
