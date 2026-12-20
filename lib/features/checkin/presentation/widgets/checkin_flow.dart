import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/week_summary.dart';
import 'checkin_pages.dart';

/// The story-like flow: a progress bar of segments on top, the pages in a
/// [PageView] (swipe or Continue), "Skip" to jump to the last page and a
/// close mark. Reaching the last page calls [onFinished] once.
class CheckinFlow extends StatefulWidget {
  const CheckinFlow({
    super.key,
    required this.summary,
    required this.onFinished,
  });

  final WeekSummary summary;
  final VoidCallback onFinished;

  @override
  State<CheckinFlow> createState() => _CheckinFlowState();
}

class _CheckinFlowState extends State<CheckinFlow> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _finished = false;

  late final List<CheckinSection> _sections = widget.summary.sections;
  bool get _isLast => _index == _sections.length - 1;

  @override
  void initState() {
    super.initState();
    // A week with a single page (only the closing one) is finished at once.
    if (_isLast) _finish();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    AppHaptics.success();
    widget.onFinished();
  }

  void _onPageChanged(int index) {
    setState(() => _index = index);
    if (_isLast) _finish();
  }

  void _goTo(int index) {
    AppHaptics.tap();
    unawaited(
      _controller.animateToPage(
        index,
        duration: context.motion(AppMotion.durationSlow),
        curve: AppMotion.easeStandard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space2,
              0,
            ),
            child: Column(
              children: [
                _ProgressSegments(count: _sections.length, index: _index),
                const SizedBox(height: AppSpacing.space1),
                Row(
                  children: [
                    IconButton(
                      key: const Key('checkinClose'),
                      tooltip: l10n.closeLabel,
                      icon: Icon(Icons.close, color: c.textMuted),
                      onPressed: () => context.router.maybePop(),
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      duration: context.motion(AppMotion.durationBase),
                      opacity: _isLast ? 0 : 1,
                      child: TextButton(
                        key: const Key('checkinSkip'),
                        onPressed: _isLast
                            ? null
                            : () => _goTo(_sections.length - 1),
                        child: Text(
                          l10n.checkinSkip,
                          style: context.textStyles.label.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: _onPageChanged,
              children: [
                for (final CheckinSection section in _sections)
                  switch (section) {
                    CheckinSection.quiet => CheckinQuietPage(
                      summary: widget.summary,
                    ),
                    CheckinSection.week => CheckinWeekPage(
                      summary: widget.summary,
                    ),
                    CheckinSection.money => CheckinMoneyPage(
                      summary: widget.summary,
                    ),
                    CheckinSection.goals => CheckinGoalsPage(
                      summary: widget.summary,
                    ),
                    CheckinSection.ahead => CheckinAheadPage(
                      summary: widget.summary,
                    ),
                    CheckinSection.done => const CheckinDonePage(),
                  },
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space6,
              AppSpacing.space2,
              AppSpacing.space6,
              AppSpacing.space4,
            ),
            child: AppButton(
              key: const Key('checkinNext'),
              label: _isLast ? l10n.doneAction : l10n.continueLabel,
              onPressed: _isLast
                  ? () => context.router.maybePop()
                  : () => _goTo(_index + 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Row(
      children: [
        for (int i = 0; i < count; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: context.motion(AppMotion.durationBase),
              curve: AppMotion.easeStandard,
              height: 4,
              decoration: BoxDecoration(
                color: i <= index ? c.accent : c.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
              ),
            ),
          ),
          if (i < count - 1) const SizedBox(width: AppSpacing.space1),
        ],
      ],
    );
  }
}
