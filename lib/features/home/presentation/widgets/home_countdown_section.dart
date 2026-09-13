import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_countdown_card.dart';
import '../../../calendar/domain/entities/event.dart';

String _subtitle(Event event) {
  final DateTime start = event.startsAt.toLocal();
  final String datePart = DateFormat('EEE, d MMM').format(start);
  if (event.allDay) return datePart;
  return '$datePart · ${DateFormat('HH:mm').format(start)}';
}

/// The pinned-event countdown, or — when nothing is pinned — a hint card
/// pointing at the Calendar tab, matching `Main.dc.html`.
class HomeCountdownSection extends StatelessWidget {
  const HomeCountdownSection({super.key, required this.countdown});

  final Event? countdown;

  @override
  Widget build(BuildContext context) {
    final Event? event = countdown;
    if (event == null) return const _PinHintCard();
    return GestureDetector(
      onTap: () => context.router.push(EventDetailRoute(eventId: event.id)),
      child: AppCountdownCard(
        title: event.title,
        target: event.startsAt,
        now: DateTime.now(),
        subtitle: _subtitle(event),
      ),
    );
  }
}

class _PinHintCard extends StatelessWidget {
  const _PinHintCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.s8,
        children: [
          Text(l10n.pinHintTitle, style: AppTextStyles.heading),
          Text(l10n.pinHintBody, style: AppTextStyles.caption),
          AppButton(
            label: l10n.openCalendar,
            variant: AppButtonVariant.ghost,
            onPressed: () => AutoTabsRouter.of(context).setActiveIndex(3),
          ),
        ],
      ),
    );
  }
}
