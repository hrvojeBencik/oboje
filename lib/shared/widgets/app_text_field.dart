import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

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
        minHeight: singleLine ? AppSizing.buttonLarge : 0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.line),
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.space3),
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
              style: context.textStyles.body,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: context.textStyles.body.copyWith(
                  color: context.colors.textMuted,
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
