import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/locale_case.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../finance/domain/monthly_budget.dart';
import '../../../finance/presentation/widgets/fund_emoji.dart';
import '../../domain/week_summary.dart';
import 'checkin_parts.dart';

/// "Your week": the dates, ticked items and new items of the week.
class CheckinWeekPage extends StatelessWidget {
  const CheckinWeekPage({super.key, required this.summary});

  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WeekSummary s = summary;
    final String partner = s.partnerName.isEmpty
        ? l10n.assigneePartner
        : s.partnerName;
    final bool split = !s.solo && (s.tickedByMe > 0 || s.tickedByPartner > 0);
    return CheckinPage(
      eyebrow: upperCase(l10n.thisWeekGroup),
      headline: s.solo
          ? l10n.checkinWeekHeadlineSolo
          : l10n.checkinWeekHeadline,
      children: [
        if (s.dateCount > 0)
          CheckinRow(
            icon: Icons.event_outlined,
            accent: true,
            title: l10n.checkinEvents(s.dateCount),
            subtitle: _titles(l10n, s.dateTitles, s.dateCount),
          ),
        if (s.tickedTotal > 0)
          CheckinRow(
            icon: Icons.check_circle_outline_rounded,
            accent: true,
            title: l10n.checkinTicked(s.tickedTotal),
            subtitle: split
                ? l10n.checkinTickedSplit(
                    s.tickedByMe,
                    s.tickedByPartner,
                    partner,
                  )
                : null,
          ),
        if (s.itemsAdded > 0)
          CheckinRow(
            icon: Icons.playlist_add_rounded,
            accent: true,
            title: l10n.checkinAdded(s.itemsAdded),
          ),
      ],
    );
  }
}

String _titles(AppLocalizations l10n, List<String> titles, int total) {
  final String joined = titles.join(', ');
  return total > titles.length
      ? '$joined ${l10n.checkinMore(total - titles.length)}'
      : joined;
}

/// "Money": spent this week, the top category and the monthly limit.
class CheckinMoneyPage extends StatelessWidget {
  const CheckinMoneyPage({super.key, required this.summary});

  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WeekMoney money = summary.money!;
    String fmt(int minor) => formatMoney(minor, currency: summary.currency);
    final String? top = money.topCategoryName;
    final MonthlyBudget? budget = money.budget;
    return CheckinPage(
      eyebrow: upperCase(l10n.tabFinance),
      headline: l10n.checkinMoneyHeadline(fmt(money.spent)),
      subhead: l10n.checkinMoneyExpenses(money.expenseCount),
      children: [
        if (top != null)
          CheckinRow(
            icon: Icons.donut_small_outlined,
            title: l10n.checkinMoneyTop(top, fmt(money.topCategoryAmount)),
          ),
        if (budget != null) _BudgetCard(budget: budget, format: fmt),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget, required this.format});

  final MonthlyBudget budget;
  final String Function(int) format;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String month = DateFormat.MMMM(
      Localizations.localeOf(context).toString(),
    ).format(budget.month);
    final int? daily = budget.dailyAllowance;
    final String text = budget.isOver
        ? l10n.checkinBudgetOver(format(budget.overBy), month)
        : budget.remaining == 0
        ? l10n.checkinBudgetUsedUp(month)
        : (daily != null && daily > 0)
        ? l10n.checkinBudgetLeft(format(budget.remaining), month, format(daily))
        : l10n.checkinBudgetLeftOnly(format(budget.remaining), month);
    final Color barColor = switch (budget.tone) {
      MonthlyBudgetTone.normal => c.accent,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            key: const Key('checkinBudgetText'),
            style: context.textStyles.heading.copyWith(
              color: budget.isOver ? c.negative : c.text,
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          AppProgressBar(value: budget.fraction, color: barColor),
        ],
      ),
    );
  }
}

/// "Savings goals": the goals that moved this week.
class CheckinGoalsPage extends StatelessWidget {
  const CheckinGoalsPage({super.key, required this.summary});

  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return CheckinPage(
      eyebrow: upperCase(l10n.checkinSectionGoals),
      headline: l10n.checkinGoalsHeadline,
      children: [
        for (final GoalWeek goal in summary.goals)
          _GoalCard(goal: goal, currency: summary.currency),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.currency});

  final GoalWeek goal;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String delta = l10n.checkinGoalDelta(
      formatMoney(goal.delta, currency: currency, showSign: true),
    );
    final String progress = goal.crossed
        ? l10n.checkinGoalCrossed
        : goal.reached
        ? l10n.checkinGoalReached
        : l10n.checkinGoalProgress(goal.percent);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FundGlyph(icon: goal.icon),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Text(
                  goal.name,
                  style: context.textStyles.heading,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                delta,
                style: context.textStyles.label.copyWith(
                  color: goal.delta >= 0 ? c.positive : c.negative,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          AppProgressBar(
            value: goal.progress,
            color: goal.reached ? c.positive : null,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            progress,
            style: context.textStyles.caption.copyWith(
              color: goal.crossed ? c.positive : c.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Next week": events, recurring payments due and list items with a date.
class CheckinAheadPage extends StatelessWidget {
  const CheckinAheadPage({super.key, required this.summary});

  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final AheadSummary ahead = summary.ahead;
    String day(DateTime d) => DateFormat.E(locale).format(d);
    String fmt(int minor) => formatMoney(minor, currency: summary.currency);
    return CheckinPage(
      eyebrow: upperCase(l10n.nextWeek),
      headline: l10n.checkinAheadHeadline,
      children: [
        if (ahead.events.isNotEmpty)
          _AheadGroup(
            label: l10n.checkinAheadEvents,
            icon: Icons.event_outlined,
            lines: [
              for (final AheadEvent e in ahead.events)
                (
                  title: e.title,
                  trailing: e.allDay
                      ? day(e.start)
                      : '${day(e.start)} ${DateFormat.Hm(locale).format(e.start)}',
                ),
            ],
          ),
        if (ahead.payments.isNotEmpty)
          _AheadGroup(
            label: l10n.checkinAheadPayments,
            icon: Icons.autorenew_rounded,
            lines: [
              for (final AheadPayment p in ahead.payments)
                (
                  title: '${p.label ?? l10n.recurringTitle} · ${fmt(p.amount)}',
                  trailing: day(p.on),
                ),
            ],
          ),
        if (ahead.items.isNotEmpty)
          _AheadGroup(
            label: l10n.checkinAheadItems,
            icon: Icons.checklist_rounded,
            lines: [
              for (final AheadItem i in ahead.items)
                (title: i.text, trailing: day(i.due)),
            ],
          ),
      ],
    );
  }
}

typedef _AheadLine = ({String title, String trailing});

class _AheadGroup extends StatelessWidget {
  const _AheadGroup({
    required this.label,
    required this.icon,
    required this.lines,
  });

  final String label;
  final IconData icon;
  final List<_AheadLine> lines;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final List<_AheadLine> shown = lines.take(checkinMaxTitles).toList();
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSizing.iconSmall, color: c.accentText),
              const SizedBox(width: AppSpacing.space2),
              Text(
                label,
                style: context.textStyles.label.copyWith(color: c.accentText),
              ),
            ],
          ),
          for (final _AheadLine line in shown) ...[
            const SizedBox(height: AppSpacing.space3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(line.title, style: context.textStyles.heading),
                ),
                const SizedBox(width: AppSpacing.space3),
                Text(
                  line.trailing,
                  style: context.textStyles.body.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ],
          if (lines.length > shown.length) ...[
            const SizedBox(height: AppSpacing.space3),
            Text(
              l10n.checkinMore(lines.length - shown.length),
              style: context.textStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}

/// One friendly line for a week with nothing to report.
class CheckinQuietPage extends StatelessWidget {
  const CheckinQuietPage({super.key, required this.summary});

  final WeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return CheckinPage(
      eyebrow: upperCase(l10n.thisWeekGroup),
      headline: l10n.checkinQuietTitle,
      subhead: l10n.checkinQuietBody,
    );
  }
}

/// The last page: a small celebration and "See you next Sunday".
class CheckinDonePage extends StatelessWidget {
  const CheckinDonePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: context.motion(AppMotion.durationSlow * 1.6),
              curve: AppMotion.easeSpring,
              builder: (BuildContext context, double t, Widget? child) =>
                  Transform.scale(
                    scale: t,
                    child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                  ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox(
                  width: 112,
                  height: 112,
                  child: Center(
                    child: Text(
                      '🎉',
                      style: TextStyle(fontSize: 52, height: 1),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space6),
            Text(
              l10n.checkinDoneTitle,
              style: context.textStyles.display,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.checkinDoneBody,
              style: context.textStyles.bodyLg.copyWith(color: c.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
