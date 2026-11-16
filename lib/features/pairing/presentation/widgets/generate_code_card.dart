import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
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
        vertical: AppSpacing.space6,
        horizontal: AppSpacing.space4,
      ),
      child: Column(
        children: [
          Text(
            partnership.inviteCode,
            style: context.textStyles.display.copyWith(
              fontSize: codeFontSize,
              letterSpacing: codeFontSize * 0.18,
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            l10n.pairingExpiresCaption(
              DateFormat('EEE, d MMM · HH:mm')
                  .format(partnership.inviteExpiresAt.toLocal()),
            ),
            style: context.textStyles.caption,
          ),
        ],
      ),
    );
  }
}
