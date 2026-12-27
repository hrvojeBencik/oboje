import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../auth/presentation/guest_account_prompt.dart';
import '../../../recap/presentation/widgets/recap_home_card.dart';
import '../../../checkin/presentation/widgets/weekly_checkin_card.dart';
import '../../domain/home_data.dart';
import '../../domain/partner_activity.dart';
import '../bloc/home_cubit.dart';
import '../bloc/home_state.dart';
import 'home_activity_section.dart';
import 'home_countdown_section.dart';
import 'home_invite_card.dart';
import 'home_lists_strip.dart';
import 'home_spend_hero.dart';
import 'home_thanks.dart';
import 'home_partner_strip.dart';
import 'home_upcoming_card.dart';
import '../../../../shared/widgets/app_skeleton.dart';

/// Nothing at all to show: no active lists, no countdown/upcoming events,
/// no partner activity and no money in or out this month. A month with
/// only income still shows the €0,00 hero, so the couple sees it counted.
bool _isEmpty(HomeData data) =>
    data.countdown == null &&
    data.activeLists.isEmpty &&
    data.upcoming.isEmpty &&
    data.activity.isEmpty &&
    data.monthSpend.expenseCount == 0 &&
    data.monthSpend.income == 0;

/// The sliver body of `HomeScreen` (inside its large-title scroll view): a loading spinner, the empty
/// state when there is nothing at all, or every section in order
/// (partner strip, the invite nudge while the user is on their own, spend
/// hero, countdown, active lists, upcoming), each separated by
/// `AppSpacing.space4`, matching `Main.dc.html`.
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
            child: Column(
              children: [
                const WeeklyCheckinCard(),
                const HomeRecapSection(),
                if (context.isSolo) const HomeInviteCard(),
                Expanded(
                  child: AppEmptyState(
                    myInitial: isGuestSpace ? null : data.myInitial,
                    partnerInitial: data.partnerInitial,
                    title: AppLocalizations.of(context).emptyHomeTitle,
                    body: AppLocalizations.of(context).emptyHomeBody,
                  ),
                ),
              ],
            ),
          ),
          HomeLoaded(:final data) => SliverList(
            delegate: SliverChildListDelegate([
              const WeeklyCheckinCard(),
              HomePartnerStrip(data: data),
              const SizedBox(height: AppSpacing.space4),
              const HomeRecapSection(),
              // Always one child: when the space ends (sign-out, or signing
              // in from a guest space) a missing one would shift the sections
              // below and rebuild them without a space to read from.
              if (context.isSolo)
                const HomeInviteCard()
              else
                const SizedBox.shrink(),
              HomeSpendHeroSection(
                summary: data.monthSpend,
                currency: data.currency,
                // Index 2 is Money in `HomeShellScreen`'s tabs.
                onTap: () => AutoTabsRouter.of(context).setActiveIndex(2),
              ),
              const SizedBox(height: AppSpacing.space4),
              HomeCountdownSection(countdown: data.countdown),
              const SizedBox(height: AppSpacing.space4),
              HomeActivitySection(
                data: data,
                onThank: context.isSolo
                    ? null
                    : (PartnerActivity a) => unawaited(thankForActivity(a)),
              ),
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
