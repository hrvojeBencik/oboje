import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_text_field.dart';

/// The inline text field shown below the chip row once "Note" is tapped,
/// matching `AddExpense.dc.html`. Owns its own `TextEditingController` so
/// callers don't have to manage its lifecycle.
class NoteField extends StatefulWidget {
  const NoteField({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<NoteField> {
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
    return AppTextField(
      controller: _controller,
      hint: l10n.noteHint,
      autofocus: true,
      onChanged: widget.onChanged,
    );
  }
}
