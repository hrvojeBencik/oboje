import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../domain/agenda_group.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/device_events.dart';
import '../../domain/entities/event.dart';
import 'agenda_event_row.dart';
import '../../../../shared/widgets/app_swipe_to_delete.dart';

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
    this.deviceById = const <String, DeviceEvent>{},
  });

  final AgendaGroup group;
  final Set<String> pinnedIds;
  final ValueChanged<Event> onTap;
  final ValueChanged<String> onDelete;

  /// Replaces the section caption (used for a single selected day).
  final String? title;

  /// The phone events among [group], by their stand-in id. Those rows are
  /// read-only, like a partner's personal event: no swipe to delete, and a
  /// tap opens the same [onTap].
  final Map<String, DeviceEvent> deviceById;

  String _label(AppLocalizations l10n) => switch (group.section) {
    AgendaSection.today => l10n.todayGroup,
    AgendaSection.thisWeek => l10n.thisWeekGroup,
    AgendaSection.later => l10n.laterGroup,
  };

  /// A repeating row deletes the whole series, so swiping it asks first
  /// (same wording as the event detail screen); one-offs keep the plain
  /// swipe (with undo, see `CalendarCubit.deleteEvent`).
  Future<bool> _confirmDeleteSeries(BuildContext context, Event event) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return showAppConfirmDialog(
      context,
      title: l10n.deleteEvent,
      body: l10n.deleteRepeatingEventConfirm(event.title),
      cancelLabel: l10n.settingsCancel,
      confirmLabel: l10n.deleteEvent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool showDateInCaption = group.section == AgendaSection.later;
    final int count = group.events.length;
    final String? userId = getIt<CurrentPartnership>().userId;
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
                if (isDeviceEventId(group.events[i].id) ||
                    !group.events[i].isEditableBy(userId))
                  AgendaEventRow(
                    key: ValueKey<String>(
                      '${group.events[i].id}-'
                      '${group.events[i].startsAt.millisecondsSinceEpoch}',
                    ),
                    event: group.events[i],
                    isPinned: pinnedIds.contains(group.events[i].id),
                    deviceEvent: deviceById[group.events[i].id],
                    showDateInCaption: showDateInCaption,
                    showDivider: i < count - 1,
                    onTap: () => onTap(group.events[i]),
                  )
                else
                  AppSwipeToDelete(
                    key: ValueKey<String>(
                      '${group.events[i].id}-'
                      '${group.events[i].startsAt.millisecondsSinceEpoch}',
                    ),
                    borderRadius: AppSwipeToDelete.radiusFor(
                      i,
                      count,
                      AppRadius.radiusMd,
                    ),
                    peekKey: i == 0 ? 'swipe:events' : null,
                    confirmDismiss:
                        group.events[i].repeatRule == RepeatRule.never
                        ? null
                        : () => _confirmDeleteSeries(context, group.events[i]),
                    // A series asks for confirmation, whose dialog warns.
                    onUpdate: group.events[i].repeatRule == RepeatRule.never
                        ? null
                        : (_) {},
                    onDismissed: () => onDelete(group.events[i].id),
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
