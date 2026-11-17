import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/home_data.dart';
import '../bloc/home_cubit.dart';
import '../bloc/home_state.dart';
import 'home_activity_section.dart';
import 'home_countdown_section.dart';
import 'home_lists_strip.dart';
import 'home_balance_hero.dart';
import 'home_partner_strip.dart';
import 'home_upcoming_card.dart';
import '../../../../shared/widgets/app_skeleton.dart';

/// Nothing at all to show: no active lists, no countdown/upcoming events,
/// and no transaction recorded yet.
bool _isEmpty(HomeData data) =>
    data.countdown == null &&
    data.activeLists.isEmpty &&
    data.upcoming.isEmpty &&
    data.activity.isEmpty &&
    data.balance.since == null;

/// The sliver body of `HomeScreen` (inside its large-title scroll view): a loading spinner, the empty
/// state when there is nothing at all, or every section in order
/// (partner strip, balance hero, countdown, active lists, upcoming), each
/// separated by `AppSpacing.space4`, matching `Main.dc.html`.
class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (BuildContext context, HomeState state) {
        return switch (state) {
          HomeLoading() => const SliverToBoxAdapter(child: AppSkeletonList()),
          HomeLoaded(:final data) when _isEmpty(data) => SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              myInitial: data.myInitial,
              partnerInitial: data.partnerInitial,
              title: AppLocalizations.of(context).emptyHomeTitle,
              body: AppLocalizations.of(context).emptyHomeBody,
            ),
          ),
          HomeLoaded(:final data) => SliverList(
            delegate: SliverChildListDelegate([
              HomePartnerStrip(data: data),
              const SizedBox(height: AppSpacing.space4),
              HomeBalanceHero(data: data),
              const SizedBox(height: AppSpacing.space4),
              HomeCountdownSection(countdown: data.countdown),
              const SizedBox(height: AppSpacing.space4),
              HomeActivitySection(data: data),
              if (data.activity.isNotEmpty)
                const SizedBox(height: AppSpacing.space4),
              HomeListsStrip(lists: data.activeLists),
              const SizedBox(height: AppSpacing.space4),
              HomeUpcomingCard(events: data.upcoming),
            ]),
          ),
        };
      },
    );
  }
}
