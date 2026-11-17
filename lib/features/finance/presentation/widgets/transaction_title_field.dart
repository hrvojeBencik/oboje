import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// The short "What for?" line under the amount. Single line, optional,
/// centred, with a muted placeholder. It is stored as the transaction's
/// note (the data model has no separate title). Focusing it raises the
/// system keyboard; the owner listens to [focusNode] to swap the numpad.
/// Owns its `TextEditingController`.
class TransactionTitleField extends StatefulWidget {
  const TransactionTitleField({
    super.key,
    required this.initialValue,
    required this.onChanged,
    required this.focusNode,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final FocusNode focusNode;

  @override
  State<TransactionTitleField> createState() => _TransactionTitleFieldState();
}

class _TransactionTitleFieldState extends State<TransactionTitleField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return TextField(
      key: const Key('transactionTitleField'),
      controller: _controller,
      focusNode: widget.focusNode,
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.focusNode.unfocus(),
      textAlign: TextAlign.center,
      maxLines: 1,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      style: context.textStyles.bodyLg,
      cursorColor: c.accent,
      decoration: InputDecoration(
        hintText: l10n.titleFieldHint,
        hintStyle: context.textStyles.bodyLg.copyWith(color: c.textMuted),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
      ),
    );
  }
}
