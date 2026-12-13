import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/review/review_prompter.dart';
import '../../../../core/router/root_navigator.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/session/solo_scope.dart';
import '../../domain/entities/fund.dart';
import '../../domain/goal_celebration_gate.dart';
import 'goal_celebration_sheet.dart';

/// Watches savings goals on Home and Money and celebrates any newly reached
/// goal once per device (including goals reached by the partner and learned
/// about via sync).
class GoalCelebrationListener extends StatefulWidget {
  const GoalCelebrationListener({super.key, required this.child});

  final Widget child;

  @override
  State<GoalCelebrationListener> createState() =>
      _GoalCelebrationListenerState();
}

class _GoalCelebrationListenerState extends State<GoalCelebrationListener> {
  GoalCelebrationGate? _gate;
  StreamSubscription<List<Fund>>? _fundsSub;
  StreamSubscription<void>? _popupsSub;
  List<Fund> _latestFunds = const <Fund>[];
  bool _showing = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    if (!getIt.isRegistered<GoalCelebrationGate>()) return;
    _gate = getIt<GoalCelebrationGate>();
    _fundsSub = _gate!.watchFunds().listen((List<Fund> funds) {
      _latestFunds = funds;
      unawaited(_maybeCelebrate());
    });
    if (getIt.isRegistered<RootNavigator>()) {
      _popupsSub = getIt<RootNavigator>().observer.popupsCleared.listen((_) {
        unawaited(_maybeCelebrate());
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_latestFunds.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_maybeCelebrate());
      });
    }
  }

  bool _canShowHere() {
    if (!mounted) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    if (getIt.isRegistered<RootNavigator>() &&
        getIt<RootNavigator>().observer.popupOnTop) {
      return false;
    }
    return true;
  }

  Future<void> _maybeCelebrate() async {
    final GoalCelebrationGate? gate = _gate;
    if (gate == null || _showing || _checking || _latestFunds.isEmpty) return;
    if (!_canShowHere()) return;
    _checking = true;
    try {
      final Fund? fund = await gate.nextPending(_latestFunds);
      if (fund == null || !mounted || !_canShowHere()) return;
      _showing = true;
      try {
        // Presented in the same step as the check, so it never stacks on
        // another launch sheet; claimed once it is on screen.
        final Future<void> closed = showGoalCelebrationSheet(
          context,
          fund: fund,
          currency: context.partnershipCurrency,
          solo: context.isSolo,
        );
        if (await gate.claim(fund.id)) {
          Analytics.track(AnalyticsEvent.goalCelebrated);
        }
        await closed;
        if (getIt.isRegistered<ReviewPrompter>()) {
          unawaited(getIt<ReviewPrompter>().maybeAsk(ReviewMoment.goalReached));
        }
      } finally {
        _showing = false;
      }
    } finally {
      _checking = false;
    }
    if (mounted && _latestFunds.isNotEmpty) {
      unawaited(_maybeCelebrate());
    }
  }

  @override
  void dispose() {
    unawaited(_fundsSub?.cancel());
    unawaited(_popupsSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
