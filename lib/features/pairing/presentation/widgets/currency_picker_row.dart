import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';

/// Currencies offered for a new partnership, matching the currency row in
/// `PairingGenerate.dc.html`.
const List<String> pairingCurrencies = <String>[
  'EUR',
  'RSD',
  'USD',
  'GBP',
  'CHF',
];

/// Row showing [currency], opening a bottom-sheet picker when [enabled]
/// (i.e. before a code has been generated; once `PairingState.waiting` is
/// reached the currency is locked in and this is shown read-only).
class CurrencyPickerRow extends StatelessWidget {
  const CurrencyPickerRow({
    super.key,
    required this.currency,
    required this.enabled,
    required this.onChanged,
  });

  final String currency;
  final bool enabled;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? selected = await AppBottomSheet.show<String>(
      context,
      title: l10n.pairingCurrencyPickerTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final String c in pairingCurrencies)
            ListTile(
              title: Text(c, style: context.textStyles.body),
              trailing: c == currency ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(c),
            ),
        ],
      ),
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      onTap: enabled ? () => _pick(context) : null,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.pairingCurrencyLabel, style: context.textStyles.label),
              Text(
                l10n.pairingCurrencyCaption,
                style: context.textStyles.caption,
              ),
            ],
          ),
          AppChip(label: currency),
        ],
      ),
    );
  }
}
