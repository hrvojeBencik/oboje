import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/relative_time.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_avatar_pair.dart';
import '../../domain/home_data.dart';
import '../../../../core/util/first_name.dart';

/// "Mia & Luka" row: overlapping avatars, the pair's names, and — once
/// the partner's profile has loaded — a caption showing when they were
/// last active, matching `Main.dc.html`. While the user is on their own it
/// is their avatar and name alone.
class HomePartnerStrip extends StatelessWidget {
  const HomePartnerStrip({super.key, required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    if (context.isSolo) {
      return Row(
        children: [
          AppAvatar(initials: data.myInitial, size: AppSizing.avatarLarge),
          const SizedBox(width: AppSpacing.space3),
          Expanded(child: Text(data.myName, style: context.textStyles.heading)),
        ],
      );
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? lastActive = data.partnerLastActive;
    final String partnerName = data.partnerName.isEmpty
        ? l10n.formerPartner
        : data.partnerName;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AppAvatarPair(
          first: data.myInitial,
          second: data.partnerInitial,
          size: AppSizing.avatarLarge,
        ),
        const SizedBox(width: AppSpacing.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${data.myName} & $partnerName',
                style: context.textStyles.heading,
              ),
              if (lastActive != null)
                Text(
                  l10n.partnerActive(
                    firstName(partnerName),
                    relativeTime(l10n, lastActive, DateTime.now()),
                  ),
                  style: context.textStyles.caption,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
