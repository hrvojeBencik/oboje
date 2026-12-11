import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_large_title_header.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/calendar_days.dart';
import '../../domain/entities/event.dart';
import '../../domain/event_occurrences.dart';
import '../../domain/reminder_option.dart';
import '../bloc/event_detail_cubit.dart';
import '../repeat_rule_label.dart';
import '../bloc/event_detail_state.dart';
import 'event_detail_menu.dart';
import 'personal_event_marker.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';

/// The `EventDetailLoaded` body: header (back + [EventDetailMenu]),
/// pinned badge, title, a card of date/location/reminder rows, the "Show
/// countdown on Home" toggle and the Delete button, matching
/// `EventDetail.dc.html`.
class EventDetailContent extends StatelessWidget {
  const EventDetailContent({super.key, required this.state});

  final EventDetailLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EventDetailCubit cubit = context.read<EventDetailCubit>();
    final Event event = state.event;
    final bool editable = event.isEditableBy(
      getIt<CurrentPartnership>().userId,
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailHeader(event: event, editable: editable),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space8),
                  children: [
                    if (event.isPinned)
                      if (_countdownDays(event, state.now)
                          case final int days) ...[
                        AppBadge(
                          label: l10n.pinnedDays(days),
                          tone: AppBadgeTone.neutral,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                      ],
                    Text(event.title, style: context.textStyles.title),
                    if (event.isPersonal) ...[
                      const SizedBox(height: AppSpacing.space2),
                      PersonalEventMarker(event: event),
                    ],
                    const SizedBox(height: AppSpacing.space4),
                    _DetailCard(event: event, l10n: l10n),
                    // A partner's personal event is read-only: the server
                    // would reject the pin and the delete.
                    if (editable) ...[
                      const SizedBox(height: AppSpacing.space4),
                      _PinnedToggleRow(event: event, cubit: cubit, l10n: l10n),
                      const SizedBox(height: AppSpacing.space6),
                      AppButton(
                        label: l10n.deleteEvent,
                        variant: AppButtonVariant.danger,
                        onPressed: () => _delete(context, event),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static int? _countdownDays(Event event, DateTime now) {
    final EventOccurrence? occ = nextOccurrence(event, now);
    if (occ == null) return null;
    final int days = calendarDaysBetween(now, occ.start);
    return days < 0 ? 0 : days;
  }

  static String _timeCaption(
    AppLocalizations l10n,
    Event event,
    String locale,
  ) {
    final DateFormat timeFormat = DateFormat('HH:mm', locale);
    final DateTime start = event.startsAt.toLocal();
    final DateTime? ends = event.endsAt?.toLocal();
    final bool multiDay =
        ends != null &&
        DateTime(
          ends.year,
          ends.month,
          ends.day,
        ).isAfter(DateTime(start.year, start.month, start.day));
    final DateFormat dayFormat = DateFormat('EEE, d MMM', locale);
    if (event.allDay) {
      return l10n.allDay;
    }
    final String startText = timeFormat.format(start);
    if (ends == null) return startText;
    return multiDay
        ? '$startText – ${dayFormat.format(ends)} ${timeFormat.format(ends)}'
        : '$startText – ${timeFormat.format(ends)}';
  }

  /// "Weekly" or "Weekly until 31 Dec 2026"; `null` for a one-off.
  static String? _repeatLabel(
    AppLocalizations l10n,
    Event event,
    String locale,
  ) {
    if (event.repeatRule == RepeatRule.never) return null;
    final String rule = repeatRuleLabel(l10n, event.repeatRule);
    final DateTime? until = event.repeatUntil;
    if (until == null) return rule;
    return l10n.repeatsUntil(
      rule,
      DateFormat('d MMM yyyy', locale).format(until),
    );
  }

  static String _reminderLabel(AppLocalizations l10n, Event event) {
    final ReminderOption option = ReminderOptionMinutes.fromMinutes(
      event.reminderMinutes,
    );
    return switch (option) {
      ReminderOption.none => l10n.noReminder,
      ReminderOption.m15 => l10n.remindBefore(l10n.reminder15m),
      ReminderOption.h1 => l10n.remindBefore(l10n.reminder1h),
      ReminderOption.d1 => l10n.remindBefore(l10n.reminder1d),
      ReminderOption.w1 => l10n.remindBefore(l10n.reminder1w),
    };
  }

  Future<void> _delete(BuildContext context, Event event) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final EventDetailCubit cubit = context.read<EventDetailCubit>();
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteEvent,
      body: event.repeatRule == RepeatRule.never
          ? l10n.deleteEventConfirm(event.title)
          : l10n.deleteRepeatingEventConfirm(event.title),
      cancelLabel: l10n.settingsCancel,
      confirmLabel: l10n.deleteEvent,
    );
    if (!confirmed) return;
    await cubit.deleteEvent();
    if (context.mounted) unawaited(context.router.maybePop());
  }
}

/// Back button and, when the event is [editable], [EventDetailMenu], above
/// the scrollable content.
class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.event, required this.editable});

  final Event event;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    return AppLargeTitleHeader(
      backLabel: AppLocalizations.of(context).tabCalendar,
      actions: [if (editable) EventDetailMenu(event: event)],
    );
  }
}

/// The date/location/reminder rows card.
class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.event, required this.l10n});

  final Event event;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toString();
    final DateTime startsLocal = event.startsAt.toLocal();
    final DateTime? endsLocal = event.endsAt?.toLocal();
    final DateFormat dayFormat = DateFormat('EEE, d MMM yyyy', locale);
    final bool allDayRange =
        event.allDay &&
        endsLocal != null &&
        DateTime(endsLocal.year, endsLocal.month, endsLocal.day).isAfter(
          DateTime(startsLocal.year, startsLocal.month, startsLocal.day),
        );
    final String? repeat = EventDetailContent._repeatLabel(l10n, event, locale);
    return AppCard(
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.calendar_today_outlined,
            label: allDayRange
                ? '${dayFormat.format(startsLocal)} – ${dayFormat.format(endsLocal)}'
                : dayFormat.format(startsLocal),
            caption: EventDetailContent._timeCaption(l10n, event, locale),
          ),
          if (repeat != null) ...[
            Divider(height: 1, thickness: 1, color: context.colors.line),
            _DetailRow(icon: Icons.repeat, label: repeat),
          ],
          if (event.location != null && event.location!.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: context.colors.line),
            _DetailRow(
              icon: Icons.location_on_outlined,
              label: event.location!,
            ),
          ],
          Divider(height: 1, thickness: 1, color: context.colors.line),
          _DetailRow(
            icon: Icons.schedule_outlined,
            label: EventDetailContent._reminderLabel(l10n, event),
          ),
        ],
      ),
    );
  }
}

/// The "Show countdown on Home" switch row.
class _PinnedToggleRow extends StatelessWidget {
  const _PinnedToggleRow({
    required this.event,
    required this.cubit,
    required this.l10n,
  });

  final Event event;
  final EventDetailCubit cubit;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space1),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.showCountdownOnHome,
              style: context.textStyles.label,
            ),
          ),
          Switch(
            value: event.isPinned,
            activeTrackColor: context.colors.accent,
            onChanged: (bool v) {
              AppHaptics.selection();
              cubit.setPinned(v);
            },
          ),
        ],
      ),
    );
  }
}

/// One row in the detail card: a muted icon, a label and an optional
/// caption underneath, matching `EventDetail.dc.html`.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label, this.caption});

  final IconData icon;
  final String label;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: 14,
      ),
      child: Row(
        children: [
          Icon(icon, color: context.colors.textMuted),
          const SizedBox(width: AppSpacing.space3 + 2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: context.textStyles.label),
              if (caption != null)
                Text(caption!, style: context.textStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}
