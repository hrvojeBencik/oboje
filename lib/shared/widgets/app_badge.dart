import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Badge README tones. The words carry the meaning; the colour only
/// supports it.
enum AppBadgeTone {
  /// `surface-alt` with `text`: Pinned, Repeats monthly.
  neutral,

  /// `positive-soft` with `positive`: Synced, Settled.
  success,

  /// `negative-soft` with `negative`: Overdue.
  problem,

  /// `surface-alt` with `warning`: Waiting to sync, Behind.
  waiting,

  /// `accent-soft` with `accent-text`: linked money ("€89 logged"),
  /// Reached.
  linked,
}

/// A short status on a row or card (Badge README): a pill with 3/9px
/// padding and `caption` text at weight 600.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.neutral,
  });

  final String label;
  final AppBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final (Color background, Color foreground) = switch (tone) {
      AppBadgeTone.neutral => (c.surfaceAlt, c.text),
      AppBadgeTone.success => (c.positiveSoft, c.positive),
      AppBadgeTone.problem => (c.negativeSoft, c.negative),
      AppBadgeTone.waiting => (c.surfaceAlt, c.warning),
      AppBadgeTone.linked => (c.accentSoft, c.accentText),
    };
    return AnimatedContainer(
      duration: context.motion(AppMotion.durationFast),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.textStyles.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
