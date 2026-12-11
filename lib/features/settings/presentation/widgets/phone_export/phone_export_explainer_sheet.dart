import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../../shared/widgets/app_entrance.dart';

/// Explains the export before anything is asked of the phone. True when
/// the user chose Continue.
Future<bool> showPhoneExportExplainer(BuildContext context) async {
  final bool? go = await AppBottomSheet.show<bool>(
    context,
    title: AppLocalizations.of(context).phoneExportExplainerTitle,
    child: const PhoneExportExplainer(),
  );
  return go ?? false;
}

class PhoneExportExplainer extends StatelessWidget {
  const PhoneExportExplainer({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      key: const Key('phoneExportExplainer'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Point(
          index: 0,
          icon: Icons.event_available_outlined,
          text: l10n.phoneExportExplainerShared,
        ),
        _Point(
          index: 1,
          icon: Icons.sync,
          text: l10n.phoneExportExplainerBothWays,
        ),
        _Point(
          index: 2,
          icon: Icons.toggle_off_outlined,
          text: l10n.phoneExportExplainerOff,
        ),
        const SizedBox(height: AppSpacing.space4),
        AppButton(
          key: const Key('phoneExportContinue'),
          label: l10n.phoneExportContinue,
          size: AppButtonSize.large,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.index, required this.icon, required this.text});

  final int index;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppEntrance(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppSizing.icon, color: context.colors.accentText),
            const SizedBox(width: AppSpacing.space3),
            Expanded(child: Text(text, style: context.textStyles.body)),
          ],
        ),
      ),
    );
  }
}
