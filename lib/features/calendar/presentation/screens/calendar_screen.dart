import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/calendar_cubit.dart';
import '../widgets/add_event_sheet.dart';
import '../widgets/calendar_body.dart';

/// Calendar tab: header with a "+" that opens `AddEventSheet`, then the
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.calendarTitle, style: AppTextStyles.title),
                  ),
                  IconButton(
                    onPressed: () => showAddEventSheet(context),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s8),
              const Expanded(child: CalendarBody()),
            ],
          ),
        ),
      ),
    );
  }
}
