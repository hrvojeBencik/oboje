import 'package:flutter/material.dart';

import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';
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
            Text('PINNED', style: AppTextStyles.caption),
            const SizedBox(height: AppSizes.s4),
          ],
          Text(title, style: AppTextStyles.heading),
          const SizedBox(height: AppSizes.s4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$days', style: AppTextStyles.display),
              const SizedBox(width: AppSizes.s4),
              Text('days', style: AppTextStyles.label),
            ],
          ),
          const SizedBox(height: AppSizes.s4),
          Text(subtitle, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
