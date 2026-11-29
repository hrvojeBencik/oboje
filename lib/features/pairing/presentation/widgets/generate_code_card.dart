import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/partnership.dart';

/// The invite code and its expiry (CodeCells README, "Show"): the code in
/// `title` with wide (0.12em) tracking, the expiry in `caption`. Once the
/// code has expired the caption says so and offers a new one through
/// [onNewCode].
class GenerateCodeCard extends StatelessWidget {
  const GenerateCodeCard({
    super.key,
    required this.partnership,
    required this.onNewCode,
  });

  final Partnership partnership;
  final VoidCallback onNewCode;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool expired = !partnership.inviteExpiresAt.isAfter(
      DateTime.now().toUtc(),
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.space6,
        horizontal: AppSpacing.space4,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              partnership.inviteCode,
              style: context.textStyles.title.copyWith(
                letterSpacing: AppTypography.title.fontSize! * 0.12,
                color: expired ? context.colors.textMuted : null,
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            if (expired)
              GestureDetector(
                onTap: onNewCode,
                behavior: HitTestBehavior.opaque,
                child: Text(
                  l10n.pairingNewCode,
                  style: context.textStyles.label.copyWith(
                    color: context.colors.accentText,
                  ),
                ),
              )
            else
              Text(
                l10n.pairingExpiresCaption(
                  DateFormat('EEE, d MMM · HH:mm')
                      .format(partnership.inviteExpiresAt.toLocal()),
                ),
                style: context.textStyles.caption,
              ),
          ],
        ),
      ),
    );
  }
}
