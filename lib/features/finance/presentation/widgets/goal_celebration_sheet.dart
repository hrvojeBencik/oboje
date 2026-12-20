import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../../domain/entities/fund.dart';
import 'fund_emoji.dart';
import 'fund_goal_ring.dart';

/// Opens the celebratory bottom sheet for a savings goal that just reached
/// its target, firing [AppHaptics.success] once.
Future<void> showGoalCelebrationSheet(
  BuildContext context, {
  required Fund fund,
  required String currency,
  required bool solo,
}) {
  AppHaptics.success();
  return showAppModalSheet<void>(
    context,
    builder: (BuildContext sheetContext) => SafeArea(
      top: false,
      child: GoalCelebrationSheetContent(
        fund: fund,
        currency: currency,
        solo: solo,
      ),
    ),
  );
}

/// Content of [showGoalCelebrationSheet]: completed goal ring with sparkle
/// burst, localized headline, balance badge and primary dismiss button.
class GoalCelebrationSheetContent extends StatefulWidget {
  const GoalCelebrationSheetContent({
    super.key,
    required this.fund,
    required this.currency,
    required this.solo,
  });

  final Fund fund;
  final String currency;
  final bool solo;

  @override
  State<GoalCelebrationSheetContent> createState() =>
      _GoalCelebrationSheetContentState();
}

class _GoalCelebrationSheetContentState
    extends State<GoalCelebrationSheetContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || AppMotion.reduceMotion(context)) return;
      unawaited(_burst.forward(from: 0));
    });
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String body = widget.solo
        ? l10n.goalCelebrationBodySolo(widget.fund.name)
        : l10n.goalCelebrationBody(widget.fund.name);

    return Column(
      key: const Key('goalCelebrationSheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.space3),
          child: AppSheetGrabber(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space6,
            AppSpacing.space6,
            AppSpacing.space6,
            AppSpacing.space6,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppEntrance(
                index: 0,
                child: SizedBox(
                  width: 140,
                  height: 140,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      _SparkleBurst(controller: _burst),
                      FundGoalRing(
                        progress: 1,
                        size: 112,
                        strokeWidth: AppSpacing.space2,
                        child: FundGlyph(icon: widget.fund.icon, size: 42),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.positive,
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              AppEntrance(
                index: 1,
                child: Text(
                  l10n.goalCelebrationTitle,
                  textAlign: TextAlign.center,
                  style: context.textStyles.title,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              AppEntrance(
                index: 2,
                child: Text(
                  body,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodyLg.copyWith(color: c.textMuted),
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              AppEntrance(
                index: 3,
                child: AppBadge(
                  label: formatMoney(
                    widget.fund.balance,
                    currency: widget.currency,
                  ),
                  tone: AppBadgeTone.success,
                ),
              ),
              const SizedBox(height: AppSpacing.space6),
              AppButton(
                key: const Key('goalCelebrationButton'),
                label: l10n.goalCelebrationButton,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SparkleBurst extends StatelessWidget {
  const _SparkleBurst({required this.controller});

  final Animation<double> controller;

  static const List<({double angle, double dist, double size})> _dots = [
    (angle: -2.5, dist: 68, size: 8),
    (angle: -1.7, dist: 74, size: 10),
    (angle: -0.9, dist: 66, size: 7),
    (angle: -0.2, dist: 72, size: 9),
    (angle: 0.6, dist: 68, size: 8),
    (angle: 1.8, dist: 70, size: 9),
    (angle: 2.7, dist: 66, size: 7),
  ];

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final List<Color> palette = <Color>[c.accent, c.positive, c.warning];
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, _) {
        final double t = controller.value;
        if (t == 0 || t == 1) return const SizedBox.shrink();
        final double eased = Curves.easeOutCubic.transform(t);
        final double opacity = (1 - t * t).clamp(0.0, 1.0);
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            for (int i = 0; i < _dots.length; i++)
              Transform.translate(
                offset: Offset(
                  math.cos(_dots[i].angle) * _dots[i].dist * eased,
                  math.sin(_dots[i].angle) * _dots[i].dist * eased,
                ),
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: _dots[i].size,
                    height: _dots[i].size,
                    decoration: BoxDecoration(
                      color: palette[i % palette.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
