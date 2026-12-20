import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';

/// The "Scan receipt" action under the amount of the add-expense sheet: a
/// camera chip that swaps its label for "Reading…" while a photo is being
/// read (and ignores taps meanwhile).
class ScanReceiptButton extends StatelessWidget {
  const ScanReceiptButton({
    super.key,
    required this.onPressed,
    this.scanning = false,
  });

  final VoidCallback onPressed;
  final bool scanning;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // Shrinks instead of overflowing at large text sizes.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space1,
        children: [
          AppChip(
            key: const Key('scanReceiptChip'),
            icon: scanning
                ? const SizedBox.square(
                    dimension: AppSizing.iconSmall,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.document_scanner_outlined),
            label: scanning ? l10n.scanReading : l10n.scanReceiptAction,
            onTap: scanning ? null : onPressed,
          ),
          if (!scanning) const PlusBadge(),
        ],
      ),
    );
  }
}
