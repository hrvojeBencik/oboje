import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/agenda_group.dart';
import '../../domain/entities/event.dart';
import 'agenda_event_row.dart';

/// One agenda section's caption ("TODAY" / "THIS WEEK" / "LATER") plus an
/// `AppCard` of swipe-to-delete [AgendaEventRow]s, matching
/// `Calendar.dc.html`.
class AgendaGroupView extends StatelessWidget {
  const AgendaGroupView({
    super.key,
    required this.group,
    required this.pinnedIds,
    required this.onTap,
    required this.onDelete,
    this.title,
  });

  final AgendaGroup group;
  final Set<String> pinnedIds;
  final ValueChanged<Event> onTap;
  final ValueChanged<String> onDelete;

  /// Replaces the section caption (used for a single selected day).
  final String? title;

  String _label(AppLocalizations l10n) => switch (group.section) {
    AgendaSection.today => l10n.todayGroup,
    AgendaSection.thisWeek => l10n.thisWeekGroup,
    AgendaSection.later => l10n.laterGroup,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool showDateInCaption = group.section == AgendaSection.later;
    final int count = group.events.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title ?? _label(l10n),
          style: context.textStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < count; i++)
                Dismissible(
                  key: ValueKey<String>(
                    '${group.events[i].id}-'
                    '${group.events[i].startsAt.millisecondsSinceEpoch}',
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => onDelete(group.events[i].id),
                  background: const _DeleteBackground(),
                  child: AgendaEventRow(
                    event: group.events[i],
                    isPinned: pinnedIds.contains(group.events[i].id),
                    showDateInCaption: showDateInCaption,
                    showDivider: i < count - 1,
                    onTap: () => onTap(group.events[i]),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.space6),
      color: context.colors.negativeSoft,
      child: Icon(Icons.delete_outline, color: context.colors.negative),
    );
  }
}
