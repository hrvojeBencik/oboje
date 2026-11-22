import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// A single- or multi-line text input (TextField README): `surface` fill,
/// 1px `line` border, `radius-sm`, 48px high when single-line, `body-lg`
/// text and a `text-muted` placeholder. An optional [label] sits above in
/// `caption`.
///
/// Focus draws a 2px `accent-text` outline; an [errorText] draws a 2px
/// `negative` outline and shows the message underneath in `caption`. The
/// outline fades in `duration-fast`.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.hint,
    this.label,
    this.errorText,
    this.keyboardType,
    this.onSubmitted,
    this.onChanged,
    this.leading,
    this.trailing,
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

  /// Shown above the field in `caption`.
  final String? label;

  /// When set, the field takes the error outline and shows this message,
  /// which should say how to fix the input.
  final String? errorText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? leading;

  /// Shown after the text, e.g. a show-password toggle.
  final Widget? trailing;
  final bool autofocus;
  final int maxLines;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool enableSuggestions;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  FocusNode? _ownFocusNode;
  bool _focused = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocus);
      _focusNode.addListener(_onFocus);
      _focused = _focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final bool singleLine = widget.maxLines == 1;
    final bool hasError = widget.errorText != null;
    final Color outline = hasError
        ? c.negative
        : (_focused ? c.accentText : c.accentText.withValues(alpha: 0));

    final Widget field = AnimatedContainer(
      key: const Key('appTextFieldBox'),
      duration: context.motion(AppMotion.durationFast),
      curve: AppMotion.easeStandard,
      constraints: const BoxConstraints(minHeight: AppSizing.field),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: singleLine ? 0 : AppSpacing.space3,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.line, width: AppSizing.hairline),
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        // The 2px outline sits outside the hairline border, like the CSS
        // `outline` in the preview.
        boxShadow: <BoxShadow>[BoxShadow(color: outline, spreadRadius: 2)],
      ),
      child: Row(
        children: [
          if (widget.leading != null) ...[
            widget.leading!,
            const SizedBox(width: AppSpacing.space3),
          ],
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              keyboardType: widget.keyboardType,
              onSubmitted: widget.onSubmitted,
              onChanged: widget.onChanged,
              autofocus: widget.autofocus,
              maxLines: widget.maxLines,
              obscureText: widget.obscureText,
              textCapitalization: widget.textCapitalization,
              autocorrect: widget.autocorrect,
              enableSuggestions: widget.enableSuggestions,
              textInputAction: widget.textInputAction,
              style: context.textStyles.bodyLg,
              cursorColor: c.accent,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: context.textStyles.bodyLg.copyWith(
                  color: c.textMuted,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: AppSpacing.space2),
            widget.trailing!,
          ],
        ],
      ),
    );

    if (widget.label == null && !hasError) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: context.textStyles.caption),
          const SizedBox(height: 6),
        ],
        field,
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: context.textStyles.caption.copyWith(color: c.negative),
          ),
        ],
      ],
    );
  }
}
