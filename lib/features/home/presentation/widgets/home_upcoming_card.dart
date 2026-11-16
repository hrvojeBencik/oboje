import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_event_date_block.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../calendar/domain/entities/event.dart';

String _caption(AppLocalizations l10n, Event event) {
  final String time = event.allDay
      ? l10n.allDay
      : DateFormat('HH:mm').format(event.startsAt.toLocal());
  final String? location = event.location;
  return (location == null || location.isEmpty) ? time : '$time · $location';
}

/// "Upcoming" card: up to three events (already limited by `HomeCubit`),
/// matching `Main.dc.html`. Tapping a row opens its detail via
/// `_UpcomingEventRow`.
class HomeUpcomingCard extends StatelessWidget {
  const HomeUpcomingCard({super.key, required this.events});

  final List<Event> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = events.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionHeader(
          title: l10n.homeUpcoming,
          style: AppSectionHeaderStyle.heading,
        ),
        const SizedBox(height: AppSpacing.space3),
        AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < count; i++) ...[
                if (i > 0) Divider(height: 1, color: context.colors.line),
                _UpcomingEventRow(event: events[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One tappable row: date block, title and time/location caption.
class _UpcomingEventRow extends StatelessWidget {
  const _UpcomingEventRow({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: () => context.router.push(EventDetailRoute(eventId: event.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3 + 2,
        ),
        child: Row(
          spacing: AppSpacing.space3 + 2,
          children: [
            AppEventDateBlock(date: event.startsAt.toLocal()),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(event.title, style: context.textStyles.label),
                  Text(
                    _caption(l10n, event),
                    style: context.textStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
