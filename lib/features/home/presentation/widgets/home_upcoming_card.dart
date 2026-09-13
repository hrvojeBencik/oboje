import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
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
/// matching `Main.dc.html`. Tapping a row opens its detail.
class HomeUpcomingCard extends StatelessWidget {
  const HomeUpcomingCard({super.key, required this.events});

  final List<Event> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionHeader(title: l10n.homeUpcoming),
        const SizedBox(height: AppSizes.s12),
        AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < events.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                InkWell(
                  onTap: () => context.router.push(
                    EventDetailRoute(eventId: events[i].id),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.s16,
                      vertical: AppSizes.s12 + 2,
                    ),
                    child: Row(
                      spacing: AppSizes.s12 + 2,
                      children: [
                        AppEventDateBlock(date: events[i].startsAt.toLocal()),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(events[i].title, style: AppTextStyles.label),
                              Text(
                                _caption(l10n, events[i]),
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
