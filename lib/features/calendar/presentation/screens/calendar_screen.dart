import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../bloc/calendar_cubit.dart';
import '../selected_calendar_day.dart';
import '../widgets/add_event_sheet.dart';
import '../widgets/calendar_body.dart';
import '../widgets/calendar_sync_button.dart';
import '../widgets/phone_sync_paused_banner.dart';

/// Calendar tab: header with the sync button (phone calendars, as in
/// Settings) and a "+" that opens `AddEventSheet`, then the
/// agenda ([CalendarBody]), matching `Calendar.dc.html` /
/// `EmptyCalendar.dc.html`.
@RoutePage()
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CalendarCubit>(
      create: (_) => getIt<CalendarCubit>()..start(),
      child: const _CalendarScaffold(),
    );
  }
}

class _CalendarScaffold extends StatelessWidget {
  const _CalendarScaffold();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppLargeTitleScrollView(
        title: l10n.calendarTitle,
        actions: [
          const CalendarSyncButton(),
          IconButton(
            onPressed: () {
              AppHaptics.tap();
              showAddEventSheet(
                context,
                initialDay: selectedCalendarDay(
                  context.read<CalendarCubit>().state,
                ),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
        slivers: const [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space4,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: PhoneSyncPausedBanner()),
                CalendarBody(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
