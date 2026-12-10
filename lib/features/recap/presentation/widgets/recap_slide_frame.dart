import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_entrance.dart';

/// Shared visual frame for every monthly recap story slide: centered vertical
/// layout with a tinted icon badge, big headline/counter, caption, and
/// optional detail widgets below.
class RecapSlideFrame extends StatelessWidget {
  const RecapSlideFrame({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.hero,
    this.caption,
    this.details = const <Widget>[],
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final Widget hero;
  final String? caption;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppEntrance(
                index: 0,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(AppRadius.radiusLg),
                  ),
                  child: Icon(icon, size: 30, color: iconColor),
                ),
              ),
              const SizedBox(height: AppSpacing.space6),
              AppEntrance(index: 1, child: hero),
              if (caption != null) ...[
                const SizedBox(height: AppSpacing.space2),
                AppEntrance(
                  index: 2,
                  child: Text(
                    caption!,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyLg.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
              ],
              if (details.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space6),
                AppEntrance(
                  index: 3,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: details,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Two-person comparison pill row (e.g. list ticks or thank-yous exchanged).
class RecapSplitPills extends StatelessWidget {
  const RecapSplitPills({
    super.key,
    required this.firstLabel,
    required this.firstValue,
    required this.secondLabel,
    required this.secondValue,
  });

  final String firstLabel;
  final int firstValue;
  final String secondLabel;
  final int secondValue;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Row(
      spacing: AppSpacing.space3,
      children: [
        Expanded(
          child: _SplitCard(
            label: firstLabel,
            value: firstValue,
            dotColor: c.accent,
          ),
        ),
        Expanded(
          child: _SplitCard(
            label: secondLabel,
            value: secondValue,
            dotColor: c.positive,
          ),
        ),
      ],
    );
  }
}

class _SplitCard extends StatelessWidget {
  const _SplitCard({
    required this.label,
    required this.value,
    required this.dotColor,
  });

  final String label;
  final int value;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(color: c.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.space2,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                Flexible(
                  child: Text(
                    label,
                    style: context.textStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space1),
            AppTabularText('$value', style: context.textStyles.title),
          ],
        ),
      ),
    );
  }
}
