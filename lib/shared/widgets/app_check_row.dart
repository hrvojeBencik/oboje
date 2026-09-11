import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

const double _checkSize = 24;
const Duration _animationDuration = Duration(milliseconds: 200);

/// Checkable list row matching `.check` / `.strike`: 24px box, radius 8,
/// finance fill with white check when on, animated text + box, light
/// haptic on toggle.
///
/// The checkbox always toggles via [onChanged]. The text/[meta] area also
/// toggles by default, unless [onTextTap] is given, in which case tapping
/// there calls it instead (used by complex list items, where tapping the
/// text opens the item detail sheet instead of checking the item off).
class AppCheckRow extends StatelessWidget {
  const AppCheckRow({
    super.key,
    required this.text,
    required this.checked,
    required this.onChanged,
    this.trailing,
    this.subtitle,
    this.meta,
    this.onTextTap,
  });

  final String text;
  final bool checked;
  final ValueChanged<bool> onChanged;
  final Widget? trailing;
  final String? subtitle;

  /// Extra widget rendered below the text (e.g. `ComplexItemMeta`), in
  /// addition to (and independent of) the plain-string [subtitle].
  final Widget? meta;

  /// Called when the text/[meta] area is tapped, instead of toggling.
  /// `null` preserves the default whole-row-toggles behavior.
  final VoidCallback? onTextTap;

  void _handleTap() {
    HapticFeedback.lightImpact();
    onChanged(!checked);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.s12,
        horizontal: AppSizes.s4,
      ),
      child: Row(
        children: [
          InkWell(
            key: const Key('appCheckRowCheckbox'),
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            child: AnimatedContainer(
              duration: _animationDuration,
              width: _checkSize,
              height: _checkSize,
              decoration: BoxDecoration(
                color: checked ? AppColors.finance : AppColors.surface,
                border: Border.all(
                  color: checked ? AppColors.finance : AppColors.border,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: checked
                  ? const Icon(Icons.check, size: 16, color: AppColors.onAccent)
                  : null,
            ),
          ),
          const SizedBox(width: AppSizes.s12),
          Expanded(
            child: InkWell(
              onTap: onTextTap ?? _handleTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: _animationDuration,
                    style: AppTextStyles.body.copyWith(
                      color: checked
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                      decoration: checked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                    child: Text(text),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTextStyles.caption),
                  ?meta,
                ],
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
