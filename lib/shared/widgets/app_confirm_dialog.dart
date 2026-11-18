import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';
import '../../core/util/locale_case.dart';
import 'app_button.dart';
import 'app_text_field.dart';

/// Asks before something that cannot be undone (ConfirmDialog README):
/// a `surface` card with `radius-lg`, `shadow-sheet` and `space-6`
/// padding over the `scrim`; the question as the title in `heading`, the
/// [body] in muted `body` saying exactly what will be lost; then the safe
/// action as a secondary button, listed first, and the destructive one as
/// a danger button whose [confirmLabel] repeats the action.
///
/// With a [confirmPhrase] the danger button stays disabled until the user
/// types exactly that phrase into a field ([confirmPhraseHint] is its
/// hint), a deliberate second step for the most destructive actions.
///
/// Returns true only when the destructive action was chosen. Confirming
/// gives a light haptic.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
  String? confirmPhrase,
  String? confirmPhraseHint,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) => AppConfirmDialog(
      title: title,
      body: body,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      confirmPhrase: confirmPhrase,
      confirmPhraseHint: confirmPhraseHint,
    ),
  );
  return result ?? false;
}

/// The dialog drawn by [showAppConfirmDialog]; pops `false` or `true`.
class AppConfirmDialog extends StatefulWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.cancelLabel,
    required this.confirmLabel,
    this.confirmPhrase,
    this.confirmPhraseHint,
  });

  final String title;
  final String body;
  final String cancelLabel;
  final String confirmLabel;
  final String? confirmPhrase;
  final String? confirmPhraseHint;

  @override
  State<AppConfirmDialog> createState() => _AppConfirmDialogState();
}

class _AppConfirmDialogState extends State<AppConfirmDialog> {
  final TextEditingController _phrase = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The dialog asks for a destructive confirmation: one warning as it
    // appears. The buttons stay silent, the action that follows has its own.
    AppHaptics.warning();
  }

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  bool get _confirmed =>
      widget.confirmPhrase == null ||
      foldAccents(_phrase.text.trim()) == foldAccents(widget.confirmPhrase!);

  @override
  Widget build(BuildContext context) {
    final String title = widget.title;
    final String body = widget.body;
    final AppColorTokens c = context.colors;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppSpacing.space6),
      // A fixed width (up to 400) so the buttons sit side by side instead
      // of the dialog shrinking to its narrowest intrinsic width.
      child: SizedBox(
        width: (MediaQuery.sizeOf(context).width - 2 * AppSpacing.space6)
            .clamp(0, 400)
            .toDouble(),
        child: DecoratedBox(
          key: const Key('appConfirmDialogCard'),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppRadius.radiusLg),
            boxShadow: c.shadowSheet,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space6),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: context.textStyles.heading),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    body,
                    style: context.textStyles.body.copyWith(color: c.textMuted),
                  ),
                  if (widget.confirmPhrase != null) ...[
                    const SizedBox(height: AppSpacing.space3),
                    AppTextField(
                      key: const Key('appConfirmPhraseField'),
                      controller: _phrase,
                      hint: widget.confirmPhraseHint,
                      autocorrect: false,
                      enableSuggestions: false,
                      textCapitalization: TextCapitalization.characters,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.space3),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    children: [
                      AppButton(
                        label: widget.cancelLabel,
                        variant: AppButtonVariant.secondary,
                        expand: false,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      AppButton(
                        label: widget.confirmLabel,
                        variant: AppButtonVariant.danger,
                        expand: false,
                        onPressed: _confirmed
                            ? () {
                                Navigator.of(context).pop(true);
                              }
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
