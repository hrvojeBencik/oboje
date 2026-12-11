import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../../shared/widgets/app_skeleton.dart';
import '../bloc/spending_overview_cubit.dart';
import '../bloc/spending_overview_state.dart';
import '../bloc/spending_trends_cubit.dart';
import 'add_transaction_sheet.dart';
import 'spending_category_section.dart';
import 'spending_daily_chart.dart';
import 'spending_format.dart';
import 'spending_month_switcher.dart';
import 'spending_total_block.dart';
import 'spending_trends_section.dart';
import 'spending_who_paid.dart';
import '../../../../core/util/locale_case.dart';

/// The overview body: the month switcher, then (swiping sideways changes the
/// month) either the loaded content, an empty month, a skeleton or an error.
class SpendingOverviewView extends StatelessWidget {
  const SpendingOverviewView({super.key});

  /// Horizontal fling speed (logical px/s) that counts as a swipe.
  static const double _swipeVelocity = 300;

  @override
  Widget build(BuildContext context) {
    final SpendingOverviewCubit cubit = context.read<SpendingOverviewCubit>();
    return BlocConsumer<SpendingOverviewCubit, SpendingOverviewState>(
      listenWhen: (SpendingOverviewState prev, SpendingOverviewState next) =>
          next is SpendingOverviewLoaded &&
          (prev is! SpendingOverviewLoaded || prev.month != next.month),
      listener: (BuildContext context, SpendingOverviewState state) {
        if (state is SpendingOverviewLoaded) {
          context.read<SpendingTrendsCubit>().setFocusMonth(state.month);
        }
      },
      builder: (BuildContext context, SpendingOverviewState state) {
        final DateTime today = switch (state) {
          SpendingOverviewLoaded(:final DateTime today) => today,
          _ => DateTime.now(),
        };
        return Column(
          children: [
            if (state case SpendingOverviewLoaded(
              :final DateTime month,
              :final bool canGoNext,
            ))
              SpendingMonthSwitcher(
                month: month,
                today: today,
                onPrevious: cubit.previousMonth,
                onNext: canGoNext ? cubit.nextMonth : null,
              ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (DragEndDetails d) {
                  final double v = d.primaryVelocity ?? 0;
                  if (v <= -_swipeVelocity) cubit.nextMonth();
                  if (v >= _swipeVelocity) cubit.previousMonth();
                },
                child: switch (state) {
                  SpendingOverviewLoading() => const AppSkeletonList(),
                  SpendingOverviewError() => Center(
                    child: Text(AppLocalizations.of(context).genericError),
                  ),
                  SpendingOverviewLoaded() => _Loaded(state: state),
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state});

  final SpendingOverviewLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = context.partnershipCurrency;
    final bool isCurrentMonth = !state.canGoNext;

    if (state.overview.isEmpty) {
      return ListView(
        padding: const EdgeInsets.only(
          top: AppSpacing.space4,
          bottom: AppSpacing.space8,
        ),
        children: [
          AppEmptyState(
            myInitial: _initial(state.myName),
            partnerInitial: _initial(state.partnerName),
            title: l10n.overviewEmptyTitle(
              spendingMonthInSentence(context, state.month),
            ),
            body: l10n.overviewEmptyBody,
            actionLabel: l10n.emptyFinanceAction,
            actionVariant: AppButtonVariant.finance,
            onAction: () => showAddTransactionSheet(context),
          ),
          const SizedBox(height: AppSpacing.space6),
          SpendingTrendsSection(currency: currency),
        ],
      );
    }

    final List<int> byDay = state.overview.byDay;
    final int? todayIndex = isCurrentMonth ? state.today.day - 1 : null;
    int peakDay = 0;
    for (int i = 0; i < byDay.length; i++) {
      if (byDay[i] > byDay[peakDay]) peakDay = i;
    }

    return ListView(
      padding: const EdgeInsets.only(
        top: AppSpacing.space4,
        bottom: AppSpacing.space8,
      ),
      children: [
        SpendingTotalBlock(
          total: state.overview.total,
          comparison: state.comparison,
          month: state.month,
          currency: currency,
        ),
        const SizedBox(height: AppSpacing.space6),
        SpendingCategorySection(state: state, currency: currency),
        const SizedBox(height: AppSpacing.space6),
        SpendingTrendsSection(currency: currency),
        const SizedBox(height: AppSpacing.space6),
        if (!context.isSolo) ...[
          SpendingWhoPaid(
            myPaid: state.myPaid,
            partnerPaid: state.partnerPaid,
            sharedPaid: state.sharedPaid,
            partnerName: state.partnerName ?? l10n.formerPartner,
            currency: currency,
          ),
          const SizedBox(height: AppSpacing.space6),
        ],
        AppSectionHeader(title: l10n.overviewDaily),
        const SizedBox(height: AppSpacing.space2),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: SpendingDailyChart(
            byDay: byDay,
            todayIndex: todayIndex,
            semanticsLabel: l10n.overviewDailySemantics(peakDay + 1),
            animationKey: state.month,
          ),
        ),
      ],
    );
  }
}

String? _initial(String? name) =>
    name == null || name.isEmpty ? null : upperCase(name.characters.first);
