import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/agenda_group.dart';
import '../../domain/device_events.dart';
import '../../domain/entities/event.dart';
import '../bloc/calendar_cubit.dart';
import '../bloc/calendar_state.dart';
import '../selected_calendar_day.dart';
import 'add_event_sheet.dart';
import 'calendar_strip_section.dart';
import 'device_event_sheet.dart';
import 'agenda_event_row.dart';
import 'agenda_group_view.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_skeleton.dart';
import '../../../../core/util/locale_case.dart';

/// Loading/error/loaded switch plus the "Event deleted" undo SnackBar,
/// matching the pattern in `FinanceBody`
/// (../../../finance/presentation/widgets/finance_body.dart).
class CalendarBody extends StatelessWidget {
  const CalendarBody({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<CalendarCubit, CalendarState>(
          listenWhen: (CalendarState previous, CalendarState current) =>
              previous is CalendarLoaded &&
              previous.pendingDelete != null &&
              (current is! CalendarLoaded || current.pendingDelete == null),
          listener: (BuildContext context, CalendarState state) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ],
      child: BlocConsumer<CalendarCubit, CalendarState>(
        listenWhen: (CalendarState previous, CalendarState current) =>
            current is CalendarLoaded &&
            current.pendingDelete != null &&
            (previous is! CalendarLoaded ||
                previous.pendingDelete?.id != current.pendingDelete?.id),
        listener: (BuildContext context, CalendarState state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: AppSnackBarContent(
                  message: l10n.eventDeleted,
                  drain: undoSnackBarDuration(CalendarCubit.undoDelay),
                ),
                duration: undoSnackBarDuration(CalendarCubit.undoDelay),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: context.read<CalendarCubit>().undoDelete,
                ),
              ),
            );
        },
        builder: (BuildContext context, CalendarState state) {
          return switch (state) {
            CalendarLoading() => const SliverToBoxAdapter(
              child: AppSkeletonList(),
            ),
            CalendarError() => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(l10n.genericError)),
            ),
            CalendarLoaded() => _CalendarLoadedView(state: state),
          };
        },
      ),
    );
  }
}

/// A shared event opens its detail screen; one from the phone opens the
/// small read-only sheet.
void _openEvent(BuildContext context, CalendarLoaded state, Event event) {
  if (isDeviceEventId(event.id)) {
    final device = state.deviceById[event.id];
    if (device != null) showDeviceEventSheet(context, device);
    return;
  }
  context.router.push(EventDetailRoute(eventId: event.id));
}

class _CalendarLoadedView extends StatelessWidget {
  const _CalendarLoadedView({required this.state});

  final CalendarLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CalendarCubit cubit = context.read<CalendarCubit>();

    final Widget agenda;
    if (state.dayFiltered) {
      agenda = _SelectedDayAgenda(state: state);
    } else if (state.groups.isEmpty) {
      agenda = SliverFillRemaining(
        hasScrollBody: false,
        child: AppEmptyState(
          title: l10n.emptyCalendarTitle,
          body: context.isSolo
              ? l10n.emptyCalendarBodySolo
              : l10n.emptyCalendarBody,
          actionLabel: l10n.emptyCalendarAction,
          onAction: () => showAddEventSheet(
            context,
            initialDay: selectedCalendarDay(state),
          ),
        ),
      );
    } else {
      agenda = SliverPadding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space4),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            for (final group in state.groups) ...[
              AgendaGroupView(
                group: group,
                pinnedIds: state.pinnedIds,
                deviceById: state.deviceById,
                onTap: (Event event) => _openEvent(context, state, event),
                onDelete: cubit.deleteEvent,
              ),
              const SizedBox(height: AppSpacing.space4 + 4),
            ],
            _EarlierSection(state: state),
          ]),
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: CalendarStripSection(state: state, cubit: cubit),
        ),
        agenda,
      ],
    );
  }
}

/// The agenda while a day is selected on the strip: that day's header
/// ("MONDAY 16 NOVEMBER · 2") and every event covering it.
class _SelectedDayAgenda extends StatelessWidget {
  const _SelectedDayAgenda({required this.state});

  final CalendarLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CalendarCubit cubit = context.read<CalendarCubit>();
    final String locale = Localizations.localeOf(context).toString();
    if (state.dayEvents.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            l10n.calendarNothingThisDay,
            style: context.textStyles.body.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          AgendaGroupView(
            group: AgendaGroup(
              section: AgendaSection.today,
              events: state.dayEvents,
            ),
            title: upperCase(
              l10n.calendarDayHeader(
                DateFormat('EEEE d MMMM', locale).format(state.selectedDay),
                state.dayEvents.length,
              ),
            ),
            pinnedIds: state.pinnedIds,
            deviceById: state.deviceById,
            onTap: (Event event) => _openEvent(context, state, event),
            onDelete: cubit.deleteEvent,
          ),
        ]),
      ),
    );
  }
}

/// The "Earlier" expander at the bottom of the agenda: a tap target that
/// lazily loads the last 20 past events ([CalendarCubit.loadEarlier]),
/// then shows them collapsed-by-default per the plan.
class _EarlierSection extends StatelessWidget {
  const _EarlierSection({required this.state});

  final CalendarLoaded state;

  @override
  Widget build(BuildContext context) {
    if (!state.showEarlier) {
      return _EarlierToggle(onTap: context.read<CalendarCubit>().loadEarlier);
    }
    if (state.earlierEvents.isEmpty) return const SizedBox.shrink();
    return _EarlierList(events: state.earlierEvents);
  }
}

/// The collapsed "Earlier ⌄" tap target.
class _EarlierToggle extends StatelessWidget {
  const _EarlierToggle({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: TextButton(
        onPressed: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.earlier,
              style: context.textStyles.label.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            const SizedBox(width: AppSpacing.space1 + 2),
            Icon(
              Icons.keyboard_arrow_down,
              size: AppSizing.iconSmall,
              color: context.colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// The expanded list of earlier (past) events.
class _EarlierList extends StatelessWidget {
  const _EarlierList({required this.events});

  final List<Event> events;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = events.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.earlier,
          style: context.textStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < count; i++)
                AgendaEventRow(
                  event: events[i],
                  isPinned: events[i].isPinned,
                  showDateInCaption: true,
                  showDivider: i < count - 1,
                  onTap: () => context.router.push(
                    EventDetailRoute(eventId: events[i].id),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
