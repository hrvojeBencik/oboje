import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';

/// Purchase action matching `ItemDetail.dc.html`'s `.btn-finance`: a
/// "Mark as purchased" button, or, once purchased, a filled "Purchased"
/// pill (not dimmed — this is a completed state, not a disabled control)
/// next to a ghost "Undo" button.
class PurchaseButton extends StatelessWidget {
  const PurchaseButton({
    super.key,
    required this.purchased,
    required this.onToggle,
  });

  final bool purchased;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!purchased) {
      return AppButton(
        label: l10n.markPurchased,
        variant: AppButtonVariant.finance,
        onPressed: onToggle,
      );
    }
    return Row(
      children: [
        Expanded(
          child: Container(
            height: AppSizing.buttonLarge,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.accent,
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
            ),
            child: Text(
              l10n.purchased,
              style: context.textStyles.label.copyWith(
                color: context.colors.onAccent,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.space3),
        AppButton(
          label: l10n.undoPurchase,
          variant: AppButtonVariant.ghost,
          expand: false,
          onPressed: onToggle,
        ),
      ],
    );
  }
}
