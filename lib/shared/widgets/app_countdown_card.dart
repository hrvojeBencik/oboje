import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_card.dart';

/// Pinned-event countdown card: "PINNED" caption, heading title, a display
/// number of whole days remaining plus a "days" label, and a caption
/// subtitle.
class AppCountdownCard extends StatelessWidget {
  const AppCountdownCard({
    super.key,
    required this.title,
    required this.target,
    required this.now,
    required this.subtitle,
    this.pinned = true,
  });

  final String title;
  final DateTime target;
  final DateTime now;
  final String subtitle;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final int days = target.difference(now).inDays;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pinned) ...[
            Text('PINNED', style: context.textStyles.caption),
            const SizedBox(height: AppSpacing.space1),
          ],
          Text(title, style: context.textStyles.heading),
          const SizedBox(height: AppSpacing.space1),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$days', style: context.textStyles.display),
              const SizedBox(width: AppSpacing.space1),
              Text('days', style: context.textStyles.label),
            ],
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(subtitle, style: context.textStyles.caption),
        ],
      ),
    );
  }
}
