import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/partnership.dart';

/// The generated invite code and its expiry, matching the code card in
/// `PairingGenerate.dc.html`: 40px display type, 0.18em letter-spacing.
class GenerateCodeCard extends StatelessWidget {
  const GenerateCodeCard({super.key, required this.partnership});

  final Partnership partnership;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    const double codeFontSize = 40;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.s24,
        horizontal: AppSizes.s16,
      ),
      child: Column(
        children: [
          Text(
            partnership.inviteCode,
            style: AppTextStyles.display.copyWith(
              fontSize: codeFontSize,
              letterSpacing: codeFontSize * 0.18,
            ),
          ),
          const SizedBox(height: AppSizes.s12),
          Text(
            l10n.pairingExpiresCaption(
              DateFormat('EEE, d MMM · HH:mm')
                  .format(partnership.inviteExpiresAt.toLocal()),
            ),
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
