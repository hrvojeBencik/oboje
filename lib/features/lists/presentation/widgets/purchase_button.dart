import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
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
            height: AppSizes.controlHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.finance,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Text(
              l10n.purchased,
              style: AppTextStyles.button.copyWith(color: AppColors.onAccent),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.s12),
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
