import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/prefs/hint_store.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/fund.dart';
import '../../domain/fund_goal.dart';
import '../../domain/goal_celebration_gate.dart';
import 'fund_emoji.dart';
import 'fund_goal_ring.dart';
import 'fund_goal_text.dart';

/// The hero of `FundDetailScreen` for a fund with a goal: a progress ring
/// around the pot's emoji, "€1.240 of €3.000", the percent, the monthly
/// amount needed and the target date.
///
/// When a live balance change takes the fund from below its target to
/// reaching it, the ring completes, a check pops in, "Goal reached" fades
/// in and [AppHaptics.success] fires once. Opening a fund that is already
/// reached shows the finished state without any of that, and it only
/// happens again after the balance has dropped below the target.
class FundGoalHero extends StatefulWidget {
  const FundGoalHero({super.key, required this.fund, required this.currency});

  final Fund fund;
  final String currency;

  @override
  State<FundGoalHero> createState() => _FundGoalHeroState();
}

class _FundGoalHeroState extends State<FundGoalHero> {
  @override
  void didUpdateWidget(FundGoalHero old) {
    super.didUpdateWidget(old);
    if (old.fund.targetAmount == widget.fund.targetAmount &&
        goalCrossed(
          previousBalance: old.fund.balance,
          balance: widget.fund.balance,
          target: widget.fund.targetAmount,
        )) {
      AppHaptics.success();
      if (getIt.isRegistered<HintStore>()) {
        unawaited(
          getIt<HintStore>().claim(GoalCelebrationGate.keyFor(widget.fund.id)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final Fund fund = widget.fund;
    final int? target = fund.targetAmount;
    final bool reached = goalReached(balance: fund.balance, target: target);
    final String? plan = goalPlanLine(l10n, fund, currency: widget.currency);
    final DateTime? deadline = fund.deadline;
    final int percent = goalPercent(balance: fund.balance, target: target);
    final Duration pop = context.motion(AppMotion.durationBase);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space6),
      child: Column(
        spacing: AppSpacing.space3,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              FundGoalRing(
                progress: goalProgressClamped(
                  balance: fund.balance,
                  target: target,
                ),
                size: AppSizing.avatarLarge * 2,
                strokeWidth: AppSpacing.space2,
                child: FundGlyph(icon: fund.icon, size: AppSizing.fab),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: AnimatedScale(
                  key: const Key('goalCheck'),
                  scale: reached ? 1 : 0,
                  duration: pop,
                  curve: AppMotion.easeSpring,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.surface,
                        width: AppSpacing.space1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space1),
                      child: Icon(
                        Icons.check_rounded,
                        size: AppSizing.iconSmall,
                        color: c.onAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          AppTabularText(
            goalAmountLine(l10n, fund, currency: widget.currency),
            style: context.textStyles.heading,
          ),
          AnimatedSwitcher(
            duration: pop,
            child: reached
                ? Text(
                    key: const Key('goalReachedText'),
                    '${l10n.goalReached} · $percent%',
                    style: context.textStyles.label.copyWith(color: c.positive),
                  )
                : Text(
                    key: const Key('goalToGoText'),
                    '$percent% · '
                    '${l10n.toGo(formatMoney(
                      goalRemaining(balance: fund.balance, target: target),
                      currency: widget.currency,
                    ))}',
                    style: context.textStyles.caption,
                  ),
          ),
          if (plan != null)
            Text(
              plan,
              style: context.textStyles.caption,
              textAlign: TextAlign.center,
            ),
          if (deadline != null)
            Text(
              l10n.fundDeadline(DateFormat('d MMM yyyy').format(deadline)),
              style: context.textStyles.caption,
            ),
        ],
      ),
    );
  }
}
