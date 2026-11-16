import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Fill/foreground pairing for [AppBadge]; see `.badge-finance` /
/// `.badge-accent` in the design canvas.
enum AppBadgeTone { finance, accent }

/// Small pill label matching `.badge`: height 24, radius full, caption
/// text weight 600.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.finance,
  });

  final String label;
  final AppBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    // The finance tone marks a settled balance or a reached goal: success.
    final Color background = tone == AppBadgeTone.finance
        ? context.colors.positiveSoft
        : context.colors.accentSoft;
    final Color foreground = tone == AppBadgeTone.finance
        ? context.colors.positive
        : context.colors.accentText;
    return Container(
      height: AppSpacing.space6,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space2 + 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Text(
        label,
        style: context.textStyles.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
