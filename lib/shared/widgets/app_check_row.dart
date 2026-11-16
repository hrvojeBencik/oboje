import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';
import 'app_check_row_text.dart';

const double _checkSize = 24;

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
        vertical: AppSpacing.space3,
        horizontal: AppSpacing.space1,
      ),
      child: Row(
        children: [
          InkWell(
            key: const Key('appCheckRowCheckbox'),
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(AppRadius.radiusXs),
            child: AnimatedContainer(
              duration: appCheckRowAnimationDuration,
              width: _checkSize,
              height: _checkSize,
              decoration: BoxDecoration(
                color: checked ? context.colors.accent : context.colors.surface,
                border: Border.all(
                  color: checked ? context.colors.accent : context.colors.line,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(AppRadius.radiusXs),
              ),
              child: checked
                  ? Icon(Icons.check, size: 16, color: context.colors.onAccent)
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: InkWell(
              onTap: onTextTap ?? _handleTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppCheckRowText(text: text, checked: checked),
                  if (subtitle != null)
                    Text(subtitle!, style: context.textStyles.caption),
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
