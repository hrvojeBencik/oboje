import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';
import 'app_pressable.dart';

/// A compact choice or filter (Chip README): a 36px pill, `surface-alt`
/// with `text` when unselected, `accent` with `on-accent` when selected,
/// label 13/16 weight 600, 12px side padding and a 6px gap to a leading
/// [icon] (an 18px avatar for a person chip keeps its own colours).
///
/// The colour changes in `duration-fast` and a press scales to 0.96. The
/// pill is 36 high but sits in a 44px touch area.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? icon;

  /// Read by screen readers instead of [label], for chips whose value alone
  /// is ambiguous ("Time: 19:00 – 20:00").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Color background = selected ? c.accent : c.surfaceAlt;
    final Color foreground = selected ? c.onAccent : c.text;
    final Duration fast = context.motion(AppMotion.durationFast);

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: semanticLabel,
      child: SizedBox(
        height: AppSizing.tapTarget,
        child: AppPressable(
          onTap: onTap == null
              ? null
              : () {
                  AppHaptics.selection();
                  onTap!();
                },
          pressedScale: 0.96,
          builder: (BuildContext context, AppPressState state) => Center(
            child: AnimatedContainer(
              duration: fast,
              curve: AppMotion.easeStandard,
              height: AppSizing.buttonSmall,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space3,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                border: state.focused
                    ? Border.all(color: c.accentText, width: 2)
                    : null,
              ),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: foreground,
                  size: AppSizing.iconSmall,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[icon!, const SizedBox(width: 6)],
                    AnimatedDefaultTextStyle(
                      duration: fast,
                      style: context.textStyles.label.copyWith(
                        color: foreground,
                        fontSize: 13,
                        height: 16 / 13,
                      ),
                      child: semanticLabel == null
                          ? Text(label)
                          : ExcludeSemantics(child: Text(label)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
