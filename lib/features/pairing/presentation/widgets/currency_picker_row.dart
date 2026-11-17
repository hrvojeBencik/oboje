import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_currency_picker_sheet.dart';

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
    final String? selected = await showCurrencyPickerSheet(
      context,
      selected: currency,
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
