import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'avatar_scope.dart';

/// Whose avatar an [AppAvatar] is (Avatar README): [me] is the signed-in
/// user, always `me` (cobalt) on their own phone; [partner] is the other
/// person, always `partner` (orange). [neutral] is for "nobody" or an
/// unknown person and is not a person colour.
enum AppAvatarTone { me, partner, neutral }

/// A person (Avatar README): a circle in the person's colour with the
/// first letter of their name in `on-me` / `on-partner`, weight 700.
///
/// Sizes: [AppSizing.avatarLarge] (56, Home header), [AppSizing.avatar]
/// (36, default), [AppSizing.avatarSmall] (24, rows) and [sizeXs] (18,
/// inside chips). The initial scales with the size (20 / 14 / 10 / 8).
///
/// When the person has a profile photo ([AvatarScope] supplies it by
/// [tone]) it fades in over the initials, which stay as the placeholder
/// while it loads and the fallback when it cannot (offline, deleted).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    this.tone = AppAvatarTone.me,
    this.size = AppSizing.avatar,
  });

  /// Not a token: the avatar inside a person chip.
  static const double sizeXs = 18;

  final String initials;
  final AppAvatarTone tone;
  final double size;

  /// Avatar preview: 56 → 20, 36 → 14, 24 → 10, 18 → 8.
  static double fontSizeFor(double size) {
    if (size >= AppSizing.avatarLarge) return 20;
    if (size >= AppSizing.avatar) return 14;
    if (size >= AppSizing.avatarSmall) return 10;
    return 8;
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final (Color background, Color foreground) = switch (tone) {
      AppAvatarTone.me => (c.me, c.onMe),
      AppAvatarTone.partner => (c.partner, c.onPartner),
      AppAvatarTone.neutral => (c.surfaceAlt, c.text),
    };

    final AvatarImages? images = AvatarScope.maybeOf(context);
    final ImageProvider? photo = switch (tone) {
      AppAvatarTone.me => images?.mine,
      AppAvatarTone.partner => images?.partner,
      AppAvatarTone.neutral => null,
    };

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          Center(
            child: Text(
              initials,
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: AppTypography.label.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                fontSize: fontSizeFor(size),
                height: 1,
              ),
            ),
          ),
          if (photo != null)
            ClipOval(
              child: Image(
                key: const Key('appAvatarPhoto'),
                image: photo,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                gaplessPlayback: true,
                frameBuilder: (_, Widget child, int? frame, bool sync) {
                  if (sync) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: context.motion(AppMotion.durationBase),
                    child: child,
                  );
                },
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
        ],
      ),
    );
  }
}
