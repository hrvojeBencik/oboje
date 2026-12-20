import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/prefs/checkin_prefs_store.dart';
import '../../../../core/theme/theme.dart';
import '../../../checkin/data/weekly_checkin_scheduler.dart';
import 'settings_group.dart';

/// The Sunday 19:00 weekly check-in reminder switch (default on). A local
/// notification, so it lives on this device ([CheckinPrefsStore]) rather than
/// with the server-side partner-push choices above it.
class SettingsCheckinRow extends StatefulWidget {
  const SettingsCheckinRow({super.key, this.prefs, this.scheduler});

  /// Default to the registered instances; tests pass their own.
  final CheckinPrefsStore? prefs;
  final WeeklyCheckinScheduler? scheduler;

  @override
  State<SettingsCheckinRow> createState() => _SettingsCheckinRowState();
}

class _SettingsCheckinRowState extends State<SettingsCheckinRow> {
  /// `null` while the stored value is being read.
  bool? _enabled;

  CheckinPrefsStore get _prefs => widget.prefs ?? getIt<CheckinPrefsStore>();
  WeeklyCheckinScheduler get _scheduler =>
      widget.scheduler ?? getIt<WeeklyCheckinScheduler>();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final bool enabled = await _prefs.notificationEnabled();
    if (mounted) setState(() => _enabled = enabled);
  }

  void _set(bool value) {
    setState(() => _enabled = value);
    unawaited(_scheduler.setEnabled(value));
  }

  @override
  Widget build(BuildContext context) {
    final bool? enabled = _enabled;
    return SettingsRow(
      key: const Key('notifCheckinRow'),
      onTap: enabled == null ? null : () => _set(!enabled),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context).notifWeeklyCheckin,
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
