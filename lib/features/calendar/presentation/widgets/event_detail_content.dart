import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/event.dart';
import '../../domain/reminder_option.dart';
import '../bloc/event_detail_cubit.dart';
import '../bloc/event_detail_state.dart';
import 'event_detail_menu.dart';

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
    final DateTime startsLocal = event.startsAt.toLocal();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.router.maybePop(),
                    icon: const Icon(
                      Icons.chevron_left,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  EventDetailMenu(event: event),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSizes.s32),
                  children: [
                    if (event.isPinned) ...[
                      AppBadge(
                        label: l10n.pinnedDays(
                          _countdownDays(event, state.now),
                        ),
                        tone: AppBadgeTone.accent,
                      ),
                      const SizedBox(height: AppSizes.s12),
                    ],
                    Text(event.title, style: AppTextStyles.title),
                    const SizedBox(height: AppSizes.s16),
                    AppCard(
                      child: Column(
                        children: [
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: DateFormat('EEE, d MMM yyyy')
                                .format(startsLocal),
                            caption: _timeCaption(l10n, event),
                          ),
                          if (event.location != null &&
                              event.location!.isNotEmpty) ...[
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.border,
                            ),
                            _DetailRow(
                              icon: Icons.location_on_outlined,
                              label: event.location!,
                            ),
                          ],
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                          _DetailRow(
                            icon: Icons.schedule_outlined,
                            label: _reminderLabel(l10n, event),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s16),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.showCountdownOnHome,
                              style: AppTextStyles.label,
                            ),
                          ),
                          Switch(
                            value: event.isPinned,
                            activeTrackColor: AppColors.finance,
                            onChanged: cubit.setPinned,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.s24),
                    AppButton(
                      label: l10n.deleteEvent,
                      variant: AppButtonVariant.danger,
                      onPressed: () => _delete(context, event),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static int _countdownDays(Event event, DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime startsLocal = event.startsAt.toLocal();
    final DateTime eventDay = DateTime(
      startsLocal.year,
      startsLocal.month,
      startsLocal.day,
    );
    return eventDay.difference(today).inDays;
  }

  static String _timeCaption(AppLocalizations l10n, Event event) {
    if (event.allDay) return l10n.allDay;
    final DateTime start = event.startsAt.toLocal();
    final String startText = DateFormat('HH:mm').format(start);
    final DateTime? ends = event.endsAt?.toLocal();
    if (ends == null) return startText;
    return '$startText – ${DateFormat('HH:mm').format(ends)}';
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
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.deleteEvent),
        content: Text(l10n.deleteEventConfirm(event.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.deleteEvent,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await cubit.deleteEvent();
    if (context.mounted) unawaited(context.router.maybePop());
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
        horizontal: AppSizes.s16,
        vertical: 14,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textMuted),
          const SizedBox(width: AppSizes.s12 + 2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppTextStyles.label),
              if (caption != null) Text(caption!, style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}
