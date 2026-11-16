import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';
import 'app_button.dart';

/// Asks before something that cannot be undone (ConfirmDialog README):
/// a `surface` card with `radius-lg`, `shadow-sheet` and `space-6`
/// padding over the `scrim`; the question as the title in `heading`, the
/// [body] in muted `body` saying exactly what will be lost; then the safe
/// action as a secondary button, listed first, and the destructive one as
/// a danger button whose [confirmLabel] repeats the action.
///
/// Returns true only when the destructive action was chosen. Confirming
/// gives a light haptic.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String cancelLabel,
  required String confirmLabel,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) => AppConfirmDialog(
      title: title,
      body: body,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
    ),
  );
  return result ?? false;
}

/// The dialog drawn by [showAppConfirmDialog]; pops `false` or `true`.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.cancelLabel,
    required this.confirmLabel,
  });

  final String title;
  final String body;
  final String cancelLabel;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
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
                const SizedBox(height: AppSpacing.space3),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    AppButton(
                      label: cancelLabel,
                      variant: AppButtonVariant.secondary,
                      expand: false,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    AppButton(
                      label: confirmLabel,
                      variant: AppButtonVariant.danger,
                      expand: false,
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop(true);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
