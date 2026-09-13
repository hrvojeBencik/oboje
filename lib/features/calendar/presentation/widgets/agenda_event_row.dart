import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_event_date_block.dart';
import '../../domain/entities/event.dart';

/// One row in an agenda card: the 44px date block, title, caption, and a
/// pin-icon accent when [isPinned], matching `Calendar.dc.html`.
///
/// [showDateInCaption] is true for the LATER section only, where the
/// caption is prefixed with the day and month (e.g. "2 Oct · 07:45 ·
/// BEG") since the date block alone (weekday + day number) isn't enough
/// context that far out.
class AgendaEventRow extends StatelessWidget {
  const AgendaEventRow({
    super.key,
    required this.event,
    required this.isPinned,
    this.showDateInCaption = false,
    this.showDivider = true,
    this.onTap,
  });

  final Event event;
  final bool isPinned;
  final bool showDateInCaption;
  final bool showDivider;
  final VoidCallback? onTap;

  String _caption(AppLocalizations l10n) {
    final DateTime local = event.startsAt.toLocal();
    if (event.allDay) return l10n.allDay;
    final String time = DateFormat('HH:mm').format(local);
    final String? location = event.location;
    final String timeAndLocation = location == null || location.isEmpty
        ? time
        : '$time · $location';
    if (!showDateInCaption) return timeAndLocation;
    final String dayMonth = DateFormat('d MMM').format(local);
    return '$dayMonth · $timeAndLocation';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.s16,
              vertical: 14,
            ),
            child: Row(
              children: [
                AppEventDateBlock(date: event.startsAt.toLocal()),
                const SizedBox(width: AppSizes.s12 + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(event.title, style: AppTextStyles.label),
                      Text(_caption(l10n), style: AppTextStyles.caption),
                    ],
                  ),
                ),
                if (isPinned) ...[
                  const SizedBox(width: AppSizes.s8),
                  const Icon(
                    Icons.location_on_outlined,
                    size: AppSizes.iconSm,
                    color: AppColors.accent,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}
