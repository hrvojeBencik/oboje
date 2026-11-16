import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_avatar.dart';

/// The two of you (Avatar README, "Pair"): the signed-in user's avatar
/// ([first], `me`) on the left and in front, overlapping the partner's
/// ([second], `partner`) and ringed by 2px of [ringColor] (the screen
/// background by default) so the two stay apart.
///
/// The overlap follows the preview: 14 at 56, 10 at 36, 6 at 24.
class AppAvatarPair extends StatelessWidget {
  const AppAvatarPair({
    super.key,
    required this.first,
    required this.second,
    this.size = AppSizing.avatar,
    this.ringColor,
  });

  /// The signed-in user's initial.
  final String first;

  /// The partner's initial.
  final String second;
  final double size;

  /// Defaults to `bg`; pass `surface` when the pair sits on a card.
  final Color? ringColor;

  static const double _ring = 2;

  static double overlapFor(double size) {
    if (size >= AppSizing.avatarLarge) return 14;
    if (size >= AppSizing.avatar) return 10;
    return 6;
  }

  @override
  Widget build(BuildContext context) {
    final double overlap = overlapFor(size);
    return Semantics(
      container: true,
      child: SizedBox(
        height: size,
        width: size * 2 - overlap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: size - overlap,
              child: AppAvatar(
                initials: second,
                tone: AppAvatarTone.partner,
                size: size,
              ),
            ),
            Positioned(
              left: -_ring,
              top: -_ring,
              child: Container(
                key: const Key('appAvatarPairRing'),
                padding: const EdgeInsets.all(_ring),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ringColor ?? context.colors.bg,
                ),
                child: AppAvatar(initials: first, size: size),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
