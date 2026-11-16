import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_pressable.dart';

/// Surface container matching `.card`: `surface` fill, `radius-md`, no
/// shadow (cards are flat; depth comes from bg, surface and surface-alt).
///
/// A tappable card has no ripple; it settles to 0.98 while pressed
/// (`duration-fast`), like the other controls.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding, this.onTap});

  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget card = DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      ),
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
    if (onTap == null) return card;
    return AppPressable(
      onTap: onTap,
      pressedScale: 0.98,
      builder: (BuildContext context, AppPressState state) => card,
    );
  }
}
