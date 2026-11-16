import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// The 40px `radius-sm` leading tile of list cards and money rows
/// (`.tile` in the component previews), holding an icon or a short
/// monogram. [background] / [foreground] default to `surface-alt` /
/// `text`; list cards use `accent-soft` / `accent-text`.
class AppListTileIcon extends StatelessWidget {
  const AppListTileIcon({
    super.key,
    this.icon,
    this.monogram,
    this.background,
    this.foreground,
    this.dimension = size,
  }) : assert(icon != null || monogram != null);

  /// Not a token: the tile size from the previews.
  static const double size = 40;

  final IconData? icon;
  final String? monogram;
  final Color? background;
  final Color? foreground;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Color fg = foreground ?? c.text;
    return Container(
      width: dimension,
      height: dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? c.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
      ),
      child: icon != null
          ? Icon(icon, size: AppSizing.iconSmall, color: fg)
          : Text(
              monogram!,
              style: AppTypography.label.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
