import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/partnership.dart';

/// The generated invite code and its expiry (CodeCells README, "Show"):
/// the code in `title` with wide (0.12em) tracking, the expiry in
/// `caption`.
class GenerateCodeCard extends StatelessWidget {
  const GenerateCodeCard({super.key, required this.partnership});

  final Partnership partnership;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.space6,
        horizontal: AppSpacing.space4,
      ),
      child: Column(
        children: [
          Text(
            partnership.inviteCode,
            style: context.textStyles.title.copyWith(
              letterSpacing: AppTypography.title.fontSize! * 0.12,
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
