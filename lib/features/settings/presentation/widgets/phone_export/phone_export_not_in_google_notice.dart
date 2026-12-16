import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../shared/widgets/app_button.dart';

/// The events go to a calendar Google Calendar does not show (a new
/// "Oboje" calendar lives in iCloud or only on the phone) while the phone
/// has a Google account: says so, and offers to move them to a Google
/// calendar.
class PhoneExportNotInGoogleNotice extends StatelessWidget {
  const PhoneExportNotInGoogleNotice({
    super.key,
    required this.calendarName,
    required this.onMove,
  });

  final String calendarName;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('phoneExportNotInGoogle'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: AppSizing.iconSmall,
            color: context.colors.accentText,
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.phoneExportNotInGoogle(calendarName),
                  style: context.textStyles.caption,
                ),
                const SizedBox(height: AppSpacing.space3),
                AppButton(
                  key: const Key('phoneExportMoveToGoogle'),
                  label: l10n.phoneExportMoveToGoogle,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: onMove,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
