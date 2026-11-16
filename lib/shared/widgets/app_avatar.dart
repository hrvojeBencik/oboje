import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Fill color for [AppAvatar]; see `.avatar-a` / `.avatar-b` in the canvas.
/// [accent] is the signed-in user (`me`, cobalt), [finance] the partner
/// (`partner`, orange).
enum AppAvatarTone { accent, finance, neutral }

/// Circular initials avatar matching `.avatar`.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    this.tone = AppAvatarTone.accent,
    this.size = AppSizing.avatar,
  });

  final String initials;
  final AppAvatarTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color background = switch (tone) {
      AppAvatarTone.accent => context.colors.me,
      AppAvatarTone.finance => context.colors.partner,
      AppAvatarTone.neutral => context.colors.surfaceAlt,
    };
    final Color foreground = switch (tone) {
      AppAvatarTone.accent => context.colors.onMe,
      AppAvatarTone.finance => context.colors.onPartner,
      AppAvatarTone.neutral => context.colors.text,
    };

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initials,
        style: context.textStyles.label.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
