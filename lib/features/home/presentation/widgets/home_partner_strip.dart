import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/relative_time.dart';
import '../../../../shared/widgets/app_avatar_pair.dart';
import '../../domain/home_data.dart';

/// "Mia & Luka" row: overlapping avatars, the pair's names, and — once
/// the partner's profile has loaded — a caption showing when they were
/// last active, matching `Main.dc.html`.
class HomePartnerStrip extends StatelessWidget {
  const HomePartnerStrip({super.key, required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? lastActive = data.partnerLastActive;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AppAvatarPair(first: data.myInitial, second: data.partnerInitial),
        const SizedBox(width: AppSizes.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${data.myName} & ${data.partnerName}',
                style: AppTextStyles.heading,
              ),
              if (lastActive != null)
                Text(
                  l10n.partnerActive(
                    data.partnerName,
                    relativeTime(l10n, lastActive, DateTime.now()),
                  ),
                  style: AppTextStyles.caption,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
