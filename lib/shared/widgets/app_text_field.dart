import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// Text input matching `.input` in the design canvas: height 52 when
/// single-line, surface fill, 1px border, radius 12, muted hint.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.hint,
    this.keyboardType,
    this.onSubmitted,
    this.onChanged,
    this.leading,
    this.autofocus = false,
    this.maxLines = 1,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.sentences,
    this.autocorrect = true,
    this.textInputAction,
    this.focusNode,
    this.enableSuggestions = true,
  });

  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? leading;
  final bool autofocus;
  final int maxLines;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool enableSuggestions;

  @override
  Widget build(BuildContext context) {
    final bool singleLine = maxLines == 1;
    return Container(
      constraints: BoxConstraints(
        minHeight: singleLine ? AppSizes.controlHeight : 0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSizes.s12),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              onSubmitted: onSubmitted,
              onChanged: onChanged,
              autofocus: autofocus,
              maxLines: maxLines,
              obscureText: obscureText,
              textCapitalization: textCapitalization,
              autocorrect: autocorrect,
              enableSuggestions: enableSuggestions,
              textInputAction: textInputAction,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
