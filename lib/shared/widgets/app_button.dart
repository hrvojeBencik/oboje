import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

part 'app_button_palette.dart';

/// Visual treatment for [AppButton]; see `_boilerplate.html` `.btn-*`.
enum AppButtonVariant { primary, finance, secondary, ghost, danger, dark }

/// Primary call-to-action control. Matches `.btn` / `.btn-*` in the design
/// canvas: height 52, radius 12, `AppTextStyles.button` label.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;
  final bool expand;

  /// Swaps [label] for a small spinner (same size/color scheme, no
  /// layout jump) while an async action this button triggers is in
  /// flight — e.g. `AddTransactionSheet`'s Save during `submit()`. Purely
  /// visual: callers still pass `onPressed: null` themselves to actually
  /// disable the tap.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final _Palette palette = _paletteFor(variant);
    final bool disabled = onPressed == null;

    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: SizedBox(
        width: expand ? double.infinity : null,
        height: AppSizes.controlHeight,
        child: Material(
          color: palette.background,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    SizedBox(
                      width: AppSizes.s16,
                      height: AppSizes.s16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          palette.foreground,
                        ),
                      ),
                    )
                  else ...[
                    if (icon != null) ...[
                      icon!,
                      const SizedBox(width: AppSizes.s8),
                    ],
                    // `Flexible` + ellipsis rather than a bare `Text`: a
                    // narrow fixed-width button (e.g. `AppEmptyState`'s
                    // 200px action) must shrink a too-long label instead
                    // of overflowing the `Row` — which, unlike a clipped
                    // visual truncation, is a hard `FlutterError` that
                    // crashes layout entirely.
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.button.copyWith(
                          color: palette.foreground,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
