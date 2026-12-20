import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/prefs/budget_alert_prefs_store.dart';
import '../../../../core/theme/theme.dart';
import '../../../finance/data/category_budget_watcher.dart';
import 'settings_group.dart';

/// Device switch for local category budget alerts (80% / 100%, default on).
/// Lives on this device ([BudgetAlertPrefsStore]) outside the push-only block
/// in Settings -> Notifications, mirroring [SettingsCheckinRow].
class SettingsBudgetAlertsRow extends StatefulWidget {
  const SettingsBudgetAlertsRow({super.key, this.prefs, this.watcher});

  /// Default to the registered instances; tests pass their own.
  final BudgetAlertPrefsStore? prefs;
  final CategoryBudgetWatcher? watcher;

  @override
  State<SettingsBudgetAlertsRow> createState() =>
      _SettingsBudgetAlertsRowState();
}

class _SettingsBudgetAlertsRowState extends State<SettingsBudgetAlertsRow> {
  bool? _enabled;

  BudgetAlertPrefsStore get _prefs =>
      widget.prefs ?? getIt<BudgetAlertPrefsStore>();
  CategoryBudgetWatcher get _watcher =>
      widget.watcher ?? getIt<CategoryBudgetWatcher>();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final bool enabled = await _prefs.enabled();
    if (mounted) setState(() => _enabled = enabled);
  }

  void _set(bool value) {
    setState(() => _enabled = value);
    unawaited(_watcher.setAlertsEnabled(value));
  }

  @override
  Widget build(BuildContext context) {
    final bool? enabled = _enabled;
    return SettingsRow(
      key: const Key('notifBudgetAlertsRow'),
      onTap: enabled == null ? null : () => _set(!enabled),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context).notifBudgetAlerts,
              style: context.textStyles.label,
            ),
          ),
          Switch(
            value: enabled ?? true,
            onChanged: enabled == null ? null : _set,
          ),
        ],
      ),
    );
  }
}
