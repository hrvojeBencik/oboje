import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_text_field.dart';

/// A single-line note input. Owns its own `TextEditingController` so
/// callers don't have to manage its lifecycle. Takes focus only when
/// [autofocus] is set (a field revealed by tapping "Note"); a form that
/// shows it from the start must not open the keyboard on it.
class NoteField extends StatefulWidget {
  const NoteField({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.autofocus = false,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool autofocus;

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
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
    );
  }
}
