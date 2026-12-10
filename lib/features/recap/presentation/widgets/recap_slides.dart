import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../finance/presentation/widgets/fund_emoji.dart';
import '../../../finance/presentation/widgets/fund_goal_ring.dart';
import '../../domain/month_recap.dart';
import 'recap_animated_counter.dart';
import 'recap_format.dart';
import 'recap_slide_frame.dart';

/// Builds the ordered story slides for [recap], skipping every section that
/// has no data for the month.
List<Widget> buildRecapSlides(
  MonthRecap recap, {
  required String currency,
}) {
  return <Widget>[
    _RecapIntroSlide(recap: recap),
    if (recap.dates > 0) _RecapDatesSlide(dates: recap.dates),
    if (recap.ticks != null || recap.listsCompleted > 0)
      _RecapListsSlide(recap: recap),
    if (recap.spend != null)
      _RecapSpendSlide(
        spend: recap.spend!,
        solo: recap.solo,
        currency: currency,
      ),
    if (recap.goal != null)
      _RecapGoalSlide(goal: recap.goal!, currency: currency),
    if (recap.thanks != null && !recap.solo) _RecapThanksSlide(recap: recap),
    if (recap.highlight != null)
      _RecapHighlightSlide(highlight: recap.highlight!),
  ];
}

class _RecapIntroSlide extends StatelessWidget {
  const _RecapIntroSlide({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String month = formatRecapMonth(context, recap.month);
    return RecapSlideFrame(
      key: const Key('recapSlideIntro'),
      icon: Icons.auto_awesome_rounded,
      iconBackground: c.accentSoft,
      iconColor: c.accentText,
      hero: Text(
        recap.solo
            ? l10n.recapTitleSolo(month)
            : l10n.recapTitleTogether(month),
        textAlign: TextAlign.center,
        style: context.textStyles.display,
      ),
      caption: recap.solo ? l10n.recapIntroBodySolo : l10n.recapIntroBody,
    );
  }
}

class _RecapDatesSlide extends StatelessWidget {
  const _RecapDatesSlide({required this.dates});

  final int dates;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return RecapSlideFrame(
      key: const Key('recapSlideDates'),
      icon: Icons.calendar_month_rounded,
      iconBackground: c.accentSoft,
      iconColor: c.accentText,
      hero: RecapAnimatedInt(
        value: dates,
        style: context.textStyles.amountXl,
      ),
      caption: l10n.recapDatesLabel(dates),
    );
  }
}

class _RecapListsSlide extends StatelessWidget {
  const _RecapListsSlide({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final TickedRecap? ticks = recap.ticks;
    final String me = recap.myName.isEmpty ? l10n.recapYou : recap.myName;
    final String partner = recap.partnerName.isEmpty
        ? l10n.formerPartner
        : recap.partnerName;

    final Widget hero = ticks != null
        ? RecapAnimatedInt(
            value: ticks.total,
            style: context.textStyles.amountXl,
          )
        : RecapAnimatedInt(
            value: recap.listsCompleted,
            style: context.textStyles.amountXl,
          );
    final String caption = ticks != null
        ? l10n.recapTickedLabel(ticks.total)
        : l10n.recapListsLabel(recap.listsCompleted);

    return RecapSlideFrame(
      key: const Key('recapSlideLists'),
      icon: Icons.check_circle_outline_rounded,
      iconBackground: c.positiveSoft,
      iconColor: c.positive,
      hero: hero,
      caption: caption,
      details: [
        if (ticks != null &&
            !recap.solo &&
            (ticks.mine > 0 || ticks.partner > 0))
          RecapSplitPills(
            firstLabel: me,
            firstValue: ticks.mine,
            secondLabel: partner,
            secondValue: ticks.partner,
          ),
        if (ticks != null && recap.listsCompleted > 0) ...[
          const SizedBox(height: AppSpacing.space4),
          Center(
            child: AppBadge(
              label:
                  '${recap.listsCompleted} ${l10n.recapListsLabel(recap.listsCompleted)}',
              tone: AppBadgeTone.success,
            ),
          ),
        ],
      ],
    );
  }
}

class _RecapSpendSlide extends StatelessWidget {
  const _RecapSpendSlide({
    required this.spend,
    required this.solo,
    required this.currency,
  });

  final SpendRecap spend;
  final bool solo;
  final String currency;

  String? _changeLabel(AppLocalizations l10n) {
    final int? delta = spend.changePercent;
    if (delta == null) return null;
    if (delta.abs() <= 2) return l10n.recapChangeSame;
    return delta < 0
        ? l10n.recapChangeLess(delta.abs())
        : l10n.recapChangeMore(delta);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String? change = _changeLabel(l10n);
    final int? delta = spend.changePercent;

    return RecapSlideFrame(
      key: const Key('recapSlideSpend'),
      icon: Icons.account_balance_wallet_outlined,
      iconBackground: c.accentSoft,
      iconColor: c.accentText,
      hero: RecapAnimatedMoney(
        minor: spend.total,
        currency: currency,
        style: context.textStyles.amountXl,
      ),
      caption: solo ? l10n.recapSpent : l10n.recapSpentTogether,
      details: [
        if (change != null) ...[
          Center(
            child: AppBadge(
              label: change,
              tone: delta != null && delta < -2
                  ? AppBadgeTone.success
                  : AppBadgeTone.neutral,
            ),
          ),
          const SizedBox(height: AppSpacing.space5),
        ],
        if (spend.topCategories.isNotEmpty) ...[
          Text(
            l10n.recapWhereItWent,
            style: context.textStyles.caption,
          ),
          const SizedBox(height: AppSpacing.space3),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              border: Border.all(color: c.line),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                spacing: AppSpacing.space3,
                children: [
                  for (final CategorySpend cat in spend.topCategories)
                    _CategoryBar(
                      category: cat,
                      total: spend.total,
                      currency: currency,
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.category,
    required this.total,
    required this.currency,
  });

  final CategorySpend category;
  final int total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final double ratio = total <= 0 ? 0 : (category.amount / total).clamp(0, 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.space1,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                category.name,
                style: context.textStyles.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            AppTabularText(
              formatMoney(category.amount, currency: currency),
              style: context.textStyles.label,
            ),
          ],
        ),
        AppProgressBar(value: ratio),
      ],
    );
  }
}

class _RecapGoalSlide extends StatelessWidget {
  const _RecapGoalSlide({required this.goal, required this.currency});

  final GoalRecap goal;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double clamped = goal.target <= 0
        ? 0
        : (goal.balance / goal.target).clamp(0.0, 1.0);
    return Padding(
      key: const Key('recapSlideGoal'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FundGoalRing(
                progress: clamped,
                size: 136,
                strokeWidth: AppSpacing.space2,
                child: FundGlyph(icon: goal.icon, size: 48),
              ),
              const SizedBox(height: AppSpacing.space6),
              Text(
                goal.reachedThisMonth
                    ? l10n.recapGoalReached(goal.name)
                    : l10n.recapGoalAt(goal.name, goal.percent),
                textAlign: TextAlign.center,
                style: context.textStyles.title,
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                l10n.recapGoalSaved(
                  formatMoney(goal.savedThisMonth, currency: currency),
                ),
                textAlign: TextAlign.center,
                style: context.textStyles.bodyLg.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecapThanksSlide extends StatelessWidget {
  const _RecapThanksSlide({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final ThanksRecap thanks = recap.thanks!;
    final String me = recap.myName.isEmpty ? l10n.recapYou : recap.myName;
    final String partner = recap.partnerName.isEmpty
        ? l10n.formerPartner
        : recap.partnerName;

    return RecapSlideFrame(
      key: const Key('recapSlideThanks'),
      icon: Icons.favorite_rounded,
      iconBackground: c.negativeSoft,
      iconColor: c.negative,
      hero: RecapAnimatedInt(
        value: thanks.total,
        style: context.textStyles.amountXl,
      ),
      caption: l10n.recapThanksLabel(thanks.total),
      details: [
        RecapSplitPills(
          firstLabel: me,
          firstValue: thanks.fromMe,
          secondLabel: partner,
          secondValue: thanks.fromPartner,
        ),
      ],
    );
  }
}

class _RecapHighlightSlide extends StatelessWidget {
  const _RecapHighlightSlide({required this.highlight});

  final RecapHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final (IconData icon, String line) = switch (highlight) {
      GoalReachedHighlight(:final name) => (
        Icons.emoji_events_rounded,
        l10n.recapGoalReached(name),
      ),
      BusiestWeek(:final start, :final end) => (
        Icons.bolt_rounded,
        l10n.recapHighlightBusiestWeek(
          formatRecapWeekRange(context, start, end),
        ),
      ),
      TopListHighlight(:final name, :final count) => (
        Icons.checklist_rounded,
        l10n.recapHighlightTopList(name, count),
      ),
    };

    return RecapSlideFrame(
      key: const Key('recapSlideHighlight'),
      icon: icon,
      iconBackground: c.accentSoft,
      iconColor: c.accentText,
      hero: Text(
        line,
        textAlign: TextAlign.center,
        style: context.textStyles.display,
      ),
    );
  }
}
