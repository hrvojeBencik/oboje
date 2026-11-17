import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';
import 'app_pressable.dart';

part 'app_button_palette.dart';

/// Visual treatment for [AppButton] (Button README). [finance] is the old
/// name for a primary money action and now looks exactly like [primary];
/// [dark] is the inverted sign-in button.
enum AppButtonVariant {
  primary,
  finance,
  secondary,
  ghost,
  danger,
  dark,
  inverted,
}

/// Button README sizes: [large] 52px full-width at the bottom of sheets,
/// [medium] the 44px default, [small] 36px inside rows.
enum AppButtonSize { large, medium, small }

/// The one way to trigger an action: always a pill, always the `label`
/// style (Button README).
///
/// Presses scale to 0.97 in `duration-fast` and swap to the variant's
/// pressed fill; primary buttons add a light haptic. A null [onPressed]
/// disables the button (`surface-alt` fill, `text-muted` label, no
/// movement).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size,
    this.icon,
    this.expand = true,
    this.loading = false,
    this.haptic,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Defaults to [AppButtonSize.large] when [expand] (a full-width action)
  /// and [AppButtonSize.medium] otherwise.
  final AppButtonSize? size;
  final Widget? icon;
  final bool expand;

  /// Swaps [label] for a small spinner (same size, no layout jump) while an
  /// async action this button triggers is in flight. The button keeps its
  /// variant colours while loading even when [onPressed] is null, so the
  /// spinner reads as progress, not as a disabled button.
  final bool loading;

  /// Whether pressing gives the light `AppHaptics.tap`. Defaults to on for
  /// the primary and finance variants. Pass `false` when the action ends in
  /// its own `AppHaptics.success`/`error`, so one tap is one haptic.
  final bool? haptic;

  AppButtonSize get _size =>
      size ?? (expand ? AppButtonSize.large : AppButtonSize.medium);

  bool get _isPrimary =>
      variant == AppButtonVariant.primary ||
      variant == AppButtonVariant.finance;

  void _handleTap() {
    if (haptic ?? _isPrimary) AppHaptics.tap();
    onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final _Palette palette = _paletteFor(variant, colors);
    final metrics = _metricsFor(_size);
    final bool disabled = onPressed == null && !loading;
    final Duration fast = context.motion(AppMotion.durationFast);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: SizedBox(
        width: expand ? double.infinity : null,
        // A small button is 36 high but keeps a 44 touch area.
        height: metrics.height < AppSizing.tapTarget
            ? AppSizing.tapTarget
            : metrics.height,
        child: AppPressable(
          onTap: onPressed == null || loading ? null : _handleTap,
          builder: (BuildContext context, AppPressState state) {
            final Color background = disabled
                ? colors.surfaceAlt
                : (state.pressed ? palette.pressed : palette.background);
            final Color foreground = disabled
                ? colors.textMuted
                : palette.foreground;
            return Center(
              widthFactor: expand ? null : 1,
              child: AnimatedContainer(
                width: expand ? double.infinity : null,
                height: metrics.height,
                duration: fast,
                curve: AppMotion.easeStandard,
                padding: EdgeInsets.symmetric(horizontal: metrics.padding),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                  border: state.focused
                      ? Border.all(color: colors.accentText, width: 2)
                      : null,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: foreground,
                    size: AppSizing.iconSmall,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (loading)
                        SizedBox(
                          width: AppSpacing.space4,
                          height: AppSpacing.space4,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              foreground,
                            ),
                          ),
                        )
                      else ...[
                        if (icon != null) ...[
                          icon!,
                          const SizedBox(width: AppSpacing.space2),
                        ],
                        // `Flexible` + ellipsis: a narrow fixed-width button
                        // must shrink a too-long label instead of
                        // overflowing the `Row`.
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: context.textStyles.label.copyWith(
                              color: foreground,
                              fontSize: metrics.fontSize,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
