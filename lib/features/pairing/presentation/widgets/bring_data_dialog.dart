import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';

/// Asks whether what the user already has in their own space should move
/// into the shared space they are about to join. Same card as
/// `AppConfirmDialog`, but neither answer is destructive: bringing it over
/// is the primary action, starting fresh the secondary one.
///
/// Returns true to bring the data, false to start fresh, and null when the
/// dialog was dismissed (nothing is joined).
Future<bool?> showBringDataDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) => const _BringDataDialog(),
  );
}

class _BringDataDialog extends StatefulWidget {
  const _BringDataDialog();

  @override
  State<_BringDataDialog> createState() => _BringDataDialogState();
}

class _BringDataDialogState extends State<_BringDataDialog> {
  @override
  void initState() {
    super.initState();
    AppHaptics.warning();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppSpacing.space6),
      child: SizedBox(
        width: (MediaQuery.sizeOf(context).width - 2 * AppSpacing.space6)
            .clamp(0, 400)
            .toDouble(),
        child: DecoratedBox(
          key: const Key('bringDataDialogCard'),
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
                    child: Text(
                      l10n.bringDataTitle,
                      style: context.textStyles.heading,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    l10n.bringDataBody,
                    style: context.textStyles.body.copyWith(color: c.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.space6),
                  AppButton(
                    label: l10n.bringDataBring,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  AppButton(
                    label: l10n.bringDataFresh,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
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
