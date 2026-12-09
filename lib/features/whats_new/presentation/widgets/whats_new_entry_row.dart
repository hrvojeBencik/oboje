import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/whats_new_release.dart';

/// One row of release notes: a circular tinted icon badge, a bold title, and
/// one short line of warm copy. Shared by the update bottom sheet and the
/// Settings release history screen.
class WhatsNewEntryRow extends StatelessWidget {
  const WhatsNewEntryRow({super.key, required this.entry});

  static const double _iconBadgeSize = 40;

  final WhatsNewEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final (Color background, Color foreground) = switch (entry.tone) {
      WhatsNewTone.accent => (c.accentSoft, c.accentText),
      WhatsNewTone.partner => (c.partnerSoft, c.partner),
      WhatsNewTone.positive => (c.positiveSoft, c.positive),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: _iconBadgeSize,
          height: _iconBadgeSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
          ),
          child: Icon(
            entry.icon,
            size: AppSizing.iconSmall,
            color: foreground,
          ),
        ),
        const SizedBox(width: AppSpacing.space4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                entry.title(l10n),
                style: context.textStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                entry.description(l10n),
                style: context.textStyles.body.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
