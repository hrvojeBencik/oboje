import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_status.dart';
import '../../core/theme/theme.dart';

enum _BarKind { hidden, waiting, offline, problem, synced }

/// Where your changes are (SyncStatusBar README): a slim `surface-alt`
/// bar (`negative-soft` for a problem), `radius-sm`, at least 40 high,
/// 13px weight-600 text, with the top safe-area inset added inside the
/// bar so it never sits under the notch. Hidden when everything is synced; never blocks
/// input.
///
/// Waiting is in `warning`, offline in `text`, a problem in `negative`.
/// [offline] loses to a non-idle [status]: a real pending/error outcome
/// is more specific than the generic offline notice.
///
/// Motion: the bar slides down in `duration-base`; when the queue empties
/// it shows "Synced" with a `positive` tick for one second, then slides
/// away. With Reduce Motion it fades instead.
class AppSyncStatusBar extends StatefulWidget {
  const AppSyncStatusBar({
    super.key,
    required this.status,
    this.offline = false,
    this.body,
  });

  final SyncStatus status;
  final bool offline;

  /// Content shown below the bar. When set, the bar becomes a column of
  /// bar + body, and the body's `MediaQuery` loses its top padding exactly
  /// while the bar is showing (the bar has already consumed that inset).
  /// The bar's visibility and that decision come from the same state.
  final Widget? body;

  /// How long "Synced" stays after the queue empties.
  static const Duration syncedHold = Duration(seconds: 1);

  @override
  State<AppSyncStatusBar> createState() => _AppSyncStatusBarState();
}

class _AppSyncStatusBarState extends State<AppSyncStatusBar> {
  bool _showSynced = false;
  Timer? _timer;

  @override
  void didUpdateWidget(AppSyncStatusBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool wasBusy = oldWidget.status != SyncStatus.idle;
    final bool nowIdle = widget.status == SyncStatus.idle && !widget.offline;
    if (wasBusy && nowIdle) {
      _showSynced = true;
      _timer?.cancel();
      _timer = Timer(AppSyncStatusBar.syncedHold, () {
        if (mounted) setState(() => _showSynced = false);
      });
    } else if (widget.status != SyncStatus.idle || widget.offline) {
      _timer?.cancel();
      _showSynced = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  _BarKind get _kind {
    if (widget.status == SyncStatus.error) return _BarKind.problem;
    if (widget.status == SyncStatus.pending) return _BarKind.waiting;
    if (widget.offline) return _BarKind.offline;
    if (_showSynced) return _BarKind.synced;
    return _BarKind.hidden;
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = AppMotion.reduceMotion(context);
    final _BarKind kind = _kind;
    final Widget bar = AnimatedSwitcher(
      duration: reduce ? AppMotion.durationFast : AppMotion.durationBase,
      switchInCurve: AppMotion.easeStandard,
      switchOutCurve: AppMotion.easeExit,
      transitionBuilder: (Widget child, Animation<double> animation) {
        final Widget faded = FadeTransition(opacity: animation, child: child);
        if (reduce) return faded;
        return SizeTransition(
          sizeFactor: animation,
          alignment: Alignment.bottomCenter,
          child: faded,
        );
      },
      child: kind == _BarKind.hidden
          ? const SizedBox(key: ValueKey<_BarKind>(_BarKind.hidden), width: 0)
          : _Bar(key: ValueKey<_BarKind>(kind), kind: kind),
    );
    final Widget? body = widget.body;
    if (body == null) return bar;
    return Column(
      children: [
        bar,
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: kind != _BarKind.hidden,
            child: body,
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.kind});

  final _BarKind kind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final (Color fg, IconData icon, String text) = switch (kind) {
      _BarKind.problem => (c.negative, Icons.error_outline, l10n.syncError),
      _BarKind.waiting => (
        c.warning,
        Icons.cloud_upload_outlined,
        l10n.syncWaiting,
      ),
      _BarKind.offline => (c.text, Icons.cloud_off_outlined, l10n.offlineBar),
      _ => (c.positive, Icons.check, l10n.syncDone),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('appSyncStatusBar'),
        constraints: const BoxConstraints(minHeight: 40),
        // Clears the notch / Dynamic Island: the bar sits at the top of the
        // shell, so the top safe-area inset goes inside its background.
        padding: EdgeInsets.fromLTRB(
          AppSpacing.space3,
          AppSpacing.space2 + MediaQuery.paddingOf(context).top,
          AppSpacing.space3,
          AppSpacing.space2,
        ),
        decoration: BoxDecoration(
          color: kind == _BarKind.problem ? c.negativeSoft : c.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSizing.iconSmall, color: fg),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: Text(
                text,
                style: context.textStyles.label.copyWith(
                  color: fg,
                  fontSize: 13,
                  height: 18 / 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
