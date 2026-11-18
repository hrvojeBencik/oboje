import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/plus/plus_status.dart';
import '../../../../core/theme/theme.dart';
import '../../../plus/presentation/plus_gate.dart';
import 'settings_group.dart';

/// The OBOJE PLUS row: "Active until 12 Mar 2027" or "Free", opening the
/// paywall.
class SettingsPlusSection extends StatelessWidget {
  const SettingsPlusSection({super.key, this.access});

  /// Defaults to the registered `PlusAccess`; tests pass their own.
  final PlusAccess? access;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PlusAccess plus = access ?? getIt<PlusAccess>();
    return ValueListenableBuilder<PlusStatus>(
      valueListenable: plus.listenable,
      builder: (BuildContext context, PlusStatus _, Widget? child) {
        final PlusStatus status = plus.status;
        final DateTime? until = status.until;
        final String subtitle = until == null
            ? l10n.plusSettingsFree
            : l10n.plusSettingsActiveUntil(
                DateFormat('d MMM yyyy').format(until.toLocal()),
              );
        return SettingsGroup(
          caption: 'OBOJE PLUS',
          rows: <Widget>[
            SettingsRow(
              key: const Key('settingsPlusRow'),
              showChevron: true,
              onTap: () => unawaited(showPlusPaywall(context)),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Oboje Plus', style: context.textStyles.label),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          subtitle,
                          key: const Key('settingsPlusStatus'),
                          style: context.textStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
