import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// The item's text as a large, borderless field at the top of
/// `ItemDetailSheet`. Owns its `TextEditingController`, seeded once from
/// [initialValue]; later rebuilds (a partner's edit, or this sheet's own
/// save round-trip) never overwrite it, so in-progress typing is never
/// clobbered. Every change goes to [onChanged] (the cubit debounces).
class ItemDetailTitleField extends StatefulWidget {
  const ItemDetailTitleField({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<ItemDetailTitleField> createState() => _ItemDetailTitleFieldState();
}

class _ItemDetailTitleFieldState extends State<ItemDetailTitleField> {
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return TextField(
      key: const Key('itemTitleField'),
      controller: _controller,
      onChanged: widget.onChanged,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      style: context.textStyles.title,
      cursorColor: context.colors.accent,
      decoration: InputDecoration(
        hintText: l10n.itemTitleHint,
        hintStyle: context.textStyles.title.copyWith(
          color: context.colors.textMuted,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
      ),
    );
  }
}

/// The item's notes: a plain multi-line field that grows with its text.
/// Seeded once and never overwritten, like [ItemDetailTitleField].
class ItemDetailNotesField extends StatefulWidget {
  const ItemDetailNotesField({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<ItemDetailNotesField> createState() => _ItemDetailNotesFieldState();
}

class _ItemDetailNotesFieldState extends State<ItemDetailNotesField> {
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return TextField(
      key: const Key('itemNotesField'),
      controller: _controller,
      onChanged: widget.onChanged,
      minLines: 2,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      style: context.textStyles.body,
      cursorColor: context.colors.accent,
      decoration: InputDecoration(
        hintText: l10n.itemNotesHint,
        hintStyle: context.textStyles.body.copyWith(
          color: context.colors.textMuted,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
      ),
    );
  }
}
