import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/home_data.dart';
import '../bloc/home_cubit.dart';
import '../bloc/home_state.dart';
import 'home_countdown_section.dart';
import 'home_lists_strip.dart';
import 'home_month_card.dart';
import 'home_partner_strip.dart';
import 'home_upcoming_card.dart';
import '../../../../shared/widgets/app_skeleton.dart';

/// Nothing at all to show: no active lists, no countdown/upcoming events,
/// and no spend/income recorded this month.
bool _isEmpty(HomeData data) =>
    data.countdown == null &&
    data.activeLists.isEmpty &&
    data.upcoming.isEmpty &&
    data.month.spend == 0 &&
    data.month.income == 0;

/// The scrollable body of `HomeScreen`: a loading spinner, the empty
/// state when there is nothing at all, or every section in order
/// (partner strip, countdown, active lists, this month, upcoming), each
/// separated by `AppSpacing.space4`, matching `Main.dc.html`.
class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (BuildContext context, HomeState state) {
        return switch (state) {
          HomeLoading() => const AppSkeletonList(),
          HomeLoaded(:final data) when _isEmpty(data) => AppEmptyState(
            myInitial: data.myInitial,
            partnerInitial: data.partnerInitial,
            title: AppLocalizations.of(context).emptyHomeTitle,
            body: AppLocalizations.of(context).emptyHomeBody,
          ),
          HomeLoaded(:final data) => ListView(
            padding: EdgeInsets.zero,
            children: [
              HomePartnerStrip(data: data),
              const SizedBox(height: AppSpacing.space4),
              HomeCountdownSection(countdown: data.countdown),
              const SizedBox(height: AppSpacing.space4),
              HomeListsStrip(lists: data.activeLists),
              const SizedBox(height: AppSpacing.space4),
              HomeMonthCard(
                month: data.month,
                currency: data.currency,
                partnerName: data.partnerName,
              ),
              const SizedBox(height: AppSpacing.space4),
              HomeUpcomingCard(events: data.upcoming),
            ],
          ),
        };
      },
    );
  }
}
