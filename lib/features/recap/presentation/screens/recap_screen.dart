import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/month_recap.dart';
import '../widgets/recap_slides.dart';

/// Fullscreen story-like monthly recap: segmented progress bar at the top,
/// swipe or tap left/right to step through non-empty sections, and a Done
/// button on the final slide. Pops with `true` when finished, `false` when
/// closed early.
@RoutePage()
class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key, required this.recap, required this.currency});

  final MonthRecap recap;
  final String currency;

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  final PageController _controller = PageController();
  late final List<Widget> _slides = buildRecapSlides(
    widget.recap,
    currency: widget.currency,
  );
  int _index = 0;
  bool _completed = false;

  bool get _isLast => _index >= _slides.length - 1;

  @override
  void initState() {
    super.initState();
    if (_isLast) _markCompleted();
  }

  void _markCompleted() {
    if (_completed) return;
    _completed = true;
    Analytics.track(AnalyticsEvent.recapCompleted);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int next) {
    if (next < 0 || next >= _slides.length || next == _index) return;
    AppHaptics.selection();
    final Duration duration = context.motion(AppMotion.durationBase);
    if (duration == Duration.zero) {
      _controller.jumpToPage(next);
    } else {
      unawaited(
        _controller.animateToPage(
          next,
          duration: duration,
          curve: AppMotion.easeStandard,
        ),
      );
    }
  }

  void _finish() {
    AppHaptics.success();
    Navigator.of(context).pop(true);
  }

  void _onTapUp(TapUpDetails details, double width) {
    if (width <= 0) return;
    if (details.localPosition.dx < width / 3) {
      _goTo(_index - 1);
    } else if (!_isLast) {
      _goTo(_index + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space3,
                AppSpacing.space2,
                AppSpacing.space2,
              ),
              child: Row(
                spacing: AppSpacing.space2,
                children: [
                  Expanded(
                    child: _StoryProgressBars(
                      count: _slides.length,
                      current: _index,
                    ),
                  ),
                  IconButton(
                    key: const Key('recapCloseButton'),
                    tooltip: l10n.closeLabel,
                    constraints: const BoxConstraints.tightFor(
                      width: AppSizing.tapTarget,
                      height: AppSizing.tapTarget,
                    ),
                    icon: Icon(Icons.close_rounded, color: c.text),
                    onPressed: () => Navigator.of(context).pop(_isLast),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) =>
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTapUp: (TapUpDetails d) =>
                          _onTapUp(d, constraints.maxWidth),
                      child: PageView.builder(
                        key: const Key('recapPageView'),
                        controller: _controller,
                        itemCount: _slides.length,
                        onPageChanged: (int i) {
                          setState(() => _index = i);
                          if (_isLast) _markCompleted();
                        },
                        itemBuilder: (BuildContext context, int i) =>
                            _slides[i],
                      ),
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space6,
                AppSpacing.space2,
                AppSpacing.space6,
                AppSpacing.space6,
              ),
              child: AnimatedSwitcher(
                duration: context.motion(AppMotion.durationFast),
                child: _isLast
                    ? AppButton(
                        key: const Key('recapDoneButton'),
                        label: l10n.recapDone,
                        onPressed: _finish,
                      )
                    : const SizedBox(
                        key: Key('recapStepPlaceholder'),
                        height: AppSizing.buttonLarge,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryProgressBars extends StatelessWidget {
  const _StoryProgressBars({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Duration duration = context.motion(AppMotion.durationBase);
    return Row(
      spacing: AppSpacing.space1,
      children: [
        for (int i = 0; i < count; i++)
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radiusPill),
              child: Container(
                height: 3,
                color: c.line,
                alignment: AlignmentDirectional.centerStart,
                child: AnimatedFractionallySizedBox(
                  duration: duration,
                  curve: AppMotion.easeStandard,
                  widthFactor: i <= current ? 1 : 0,
                  child: ColoredBox(color: c.accent),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
