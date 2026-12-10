import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/theme.dart';
import '../../core/util/calendar_days.dart';
import 'app_amount_text.dart';
import 'app_card.dart';

/// Days left until a pinned event (CountdownCard README): on the left a
/// `caption` overline ("Pinned"), the title in `heading` and the
/// [subtitle] in `caption`; on the right the count, "12 d", then
/// "Tomorrow", then "Today".
///
/// As a plain `surface` card the count is in `title`; with [hero] (the
/// nearest pinned event on Calendar) the card takes the `hero` surface and
/// the count is in `amount-xl`. The digits roll when the day changes.
class AppCountdownCard extends StatelessWidget {
  const AppCountdownCard({
    super.key,
    required this.title,
    required this.target,
    required this.now,
    required this.subtitle,
    this.pinned = true,
    this.hero = false,
  });

  final String title;
  final DateTime target;
  final DateTime now;
  final String subtitle;
  final bool pinned;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final int days = calendarDaysBetween(now, target);
    final String count = switch (days) {
      <= 0 => l10n.today,
      1 => l10n.countdownTomorrow,
      _ => l10n.countdownDaysShort(days),
    };
    final Color fg = hero ? c.onHero : c.text;
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: hero ? c.onHero.withValues(alpha: 0.74) : c.textMuted,
    );
    final TextStyle countStyle =
        (hero ? context.textStyles.amountXl : context.textStyles.title)
            .copyWith(color: fg);

    final Widget content = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pinned) Text(l10n.pinnedLabel, style: caption),
              Text(
                title,
                style: context.textStyles.heading.copyWith(color: fg),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(subtitle, style: caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.space3),
        AppAmountText(count, style: countStyle),
      ],
    );

    if (!hero) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: content,
      );
    }
    return Container(
      key: const Key('appCountdownHero'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: c.hero,
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      child: content,
    );
  }
}
