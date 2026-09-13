import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// 44x44 date badge used by agenda rows (`AgendaEventRow`,
/// ../../features/calendar/presentation/widgets/agenda_event_row.dart)
/// and Home's "Upcoming" card (Task 3): accent-soft background, weekday
/// abbreviation caption over the plain day number, matching
/// `Calendar.dc.html` / `Main.dc.html`.
class AppEventDateBlock extends StatelessWidget {
  const AppEventDateBlock({super.key, required this.date});

  /// The event's start date, already in the zone it should display in
  /// (callers pass `startsAt.toLocal()`).
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.s48 - 4,
      height: AppSizes.s48 - 4,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('EEE').format(date),
            style: AppTextStyles.caption.copyWith(color: AppColors.accentText),
          ),
          Text('${date.day}', style: AppTextStyles.label),
        ],
      ),
    );
  }
}
