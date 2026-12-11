import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../plus/presentation/widgets/plus_badge.dart';
import '../settings_group.dart';

/// "Add Oboje events to my calendar" with its Plus badge, hint and switch.
class PhoneExportSwitchRow extends StatelessWidget {
  const PhoneExportSwitchRow({
    super.key,
    required this.on,
    required this.onChanged,
  });

  final bool on;

  /// `null` while busy.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ValueChanged<bool>? changed = onChanged;
    return SettingsRow(
      key: const Key('phoneExportRow'),
      onTap: changed == null ? null : () => changed(!on),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: AppSpacing.space2,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.phoneExport,
                        style: context.textStyles.label,
                      ),
                    ),
                    const PlusBadge(),
                  ],
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(l10n.phoneExportHint, style: context.textStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Switch(
            key: const Key('phoneExportSwitch'),
            value: on,
            onChanged: changed,
          ),
        ],
      ),
    );
  }
}
