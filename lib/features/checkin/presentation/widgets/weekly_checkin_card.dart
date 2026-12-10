import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/prefs/checkin_prefs_store.dart';
import '../../../../core/prefs/hint_store.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/clock.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/weekly_checkin_scheduler.dart';
import '../../domain/checkin_week.dart';

/// "Your week together" on top of Home, Sunday 00:00 to Monday 23:59: opens
/// the weekly check-in. Hidden once that week is finished or swiped away
/// (stored on this device, see [CheckinPrefsStore]); the next Sunday brings
/// it back. Draws nothing until it knows whether it should show, so it never
/// flashes in for someone who already finished.
class WeeklyCheckinCard extends StatefulWidget {
  const WeeklyCheckinCard({
    super.key,
    this.prefs,
    this.scheduler,
    this.clock,
    this.hints,
  });

  /// Default to the registered instances; tests pass their own.
  final CheckinPrefsStore? prefs;
  final WeeklyCheckinScheduler? scheduler;
  final Clock? clock;
  final HintStore? hints;

  @override
  State<WeeklyCheckinCard> createState() => _WeeklyCheckinCardState();
}

class _WeeklyCheckinCardState extends State<WeeklyCheckinCard> {
  /// `null` while the stored answer is being read.
  bool? _visible;
  late final AppLifecycleListener _lifecycle;

  CheckinPrefsStore? get _prefs =>
      widget.prefs ??
      (getIt.isRegistered<CheckinPrefsStore>()
          ? getIt<CheckinPrefsStore>()
          : null);

  WeeklyCheckinScheduler? get _scheduler =>
      widget.scheduler ??
      (getIt.isRegistered<WeeklyCheckinScheduler>()
          ? getIt<WeeklyCheckinScheduler>()
          : null);

  HintStore? get _hints =>
      widget.hints ??
      (getIt.isRegistered<HintStore>() ? getIt<HintStore>() : null);

  DateTime _now() =>
      widget.clock?.now() ??
      (getIt.isRegistered<Clock>() ? getIt<Clock>().now() : DateTime.now());

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_load()));
    _scheduler?.doneChanges.addListener(_onDoneChanged);
    unawaited(_load());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scheduler?.doneChanges.removeListener(_onDoneChanged);
    super.dispose();
  }

  void _onDoneChanged() => unawaited(_load());

  Future<void> _load() async {
    final CheckinPrefsStore? prefs = _prefs;
    final DateTime now = _now();
    final bool visible =
        prefs != null &&
        shouldShowCheckinCard(now: now, doneWeekKey: await prefs.doneWeekKey());
    if (mounted && _visible != visible) setState(() => _visible = visible);
    if (mounted && visible) {
      final String weekKey = CheckinWeek.reviewing(now).key;
      unawaited(_trackCardShownOnce(weekKey));
    }
  }

  Future<void> _trackCardShownOnce(String weekKey) async {
    final HintStore? hints = _hints;
    if (hints == null) return;
    if (await hints.claim('checkin_card_shown_$weekKey')) {
      Analytics.track(AnalyticsEvent.checkinCardShown);
    }
  }

  void _dismiss() {
    AppHaptics.tap();
    setState(() => _visible = false);
    Analytics.track(AnalyticsEvent.checkinDismissed);
    final String key = CheckinWeek.reviewing(_now()).key;
    final WeeklyCheckinScheduler? scheduler = _scheduler;
    if (scheduler != null) {
      unawaited(scheduler.weekDone(key));
    } else {
      unawaited(_prefs?.markWeekDone(key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool visible = _visible == true;
    return AnimatedSize(
      duration: context.motion(AppMotion.durationBase),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: context.motion(AppMotion.durationSlow),
        switchInCurve: AppMotion.easeStandard,
        transitionBuilder: (Widget child, Animation<double> animation) =>
            FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
        child: visible
            ? Dismissible(
                key: const Key('weeklyCheckinCard'),
                onDismissed: (_) => _dismiss(),
                child: _CardBody(onDismiss: _dismiss),
              )
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({required this.onDismiss});

  final VoidCallback onDismiss;

  void _open(BuildContext context) {
    AppHaptics.tap();
    Analytics.track(
      AnalyticsEvent.checkinOpened,
      props: const <String, Object?>{'source': 'card'},
    );
    unawaited(context.router.push(const WeeklyCheckinRoute()));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final BorderRadius radius = BorderRadius.circular(AppRadius.radiusMd);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.accentSoft, c.surface],
          ),
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: () => _open(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space4,
                AppSpacing.space2,
                AppSpacing.space4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.wb_twilight_rounded,
                          size: AppSizing.icon,
                          color: c.accentText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.isSolo
                                  ? l10n.checkinCardTitleSolo
                                  : l10n.checkinCardTitle,
                              style: context.textStyles.heading,
                            ),
                            const SizedBox(height: AppSpacing.space1),
                            Text(
                              l10n.checkinCardBody,
                              style: context.textStyles.body.copyWith(
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: AppSizing.tapTarget,
                        height: AppSizing.tapTarget,
                        child: IconButton(
                          key: const Key('weeklyCheckinDismiss'),
                          padding: EdgeInsets.zero,
                          tooltip: l10n.homeInviteDismiss,
                          icon: Icon(Icons.close, color: c.textMuted),
                          onPressed: onDismiss,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.space2),
                    child: AppButton(
                      key: const Key('weeklyCheckinStart'),
                      label: l10n.checkinCardAction,
                      size: AppButtonSize.small,
                      expand: false,
                      onPressed: () => _open(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
