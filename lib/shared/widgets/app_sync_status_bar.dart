import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_status.dart';
import '../../core/theme/theme.dart';

enum _PillKind { hidden, waiting, offline, problem, synced }

/// Where your changes are (SyncStatusBar README): a small `surface-alt`
/// pill (`negative-soft` for a problem), `radius-pill`, with `shadow-float`,
/// floating over the content just below the status bar / Dynamic Island.
/// It is an overlay, never a layout row: showing or hiding it cannot move
/// anything. Only the pill itself takes touches; everything around it
/// passes them through to [child].
///
/// Waiting is in `warning`, offline in `text`, a problem in `negative`.
/// [offline] loses to a non-idle [status]: a real pending/error outcome
/// is more specific than the generic offline notice.
///
/// Calm by design: "Waiting to sync" only appears when an operation is
/// still running after [showDelay], then stays at least [minVisible]; when
/// the queue empties it turns into "Synced" with a `positive` tick for
/// [syncedHold] and slides away. Offline and problem show at once and stay
/// until resolved.
///
/// Motion: the pill slides down and fades in `duration-base` (fade only
/// with Reduce Motion); between states the content cross-fades while the
/// pill's width animates.
class AppSyncStatusBar extends StatefulWidget {
  const AppSyncStatusBar({
    super.key,
    required this.status,
    this.offline = false,
    this.child,
  });

  final SyncStatus status;
  final bool offline;

  /// The content the pill floats over. Laid out exactly as if the pill did
  /// not exist.
  final Widget? child;

  /// How long an operation must take before "Waiting to sync" shows.
  static const Duration showDelay = Duration(milliseconds: 800);

  /// How long the pill stays once "Waiting to sync" has shown.
  static const Duration minVisible = Duration(milliseconds: 1200);

  /// How long "Synced" stays after the queue empties.
  static const Duration syncedHold = Duration(seconds: 1);

  @override
  State<AppSyncStatusBar> createState() => _AppSyncStatusBarState();
}

class _AppSyncStatusBarState extends State<AppSyncStatusBar> {
  _PillKind _shown = _PillKind.hidden;
  Timer? _showTimer;
  Timer? _minTimer;
  Timer? _syncedTimer;
  bool _minElapsed = true;
  bool _syncedWanted = false;

  @override
  void initState() {
    super.initState();
    _evaluate();
  }

  @override
  void didUpdateWidget(AppSyncStatusBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _evaluate();
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _minTimer?.cancel();
    _syncedTimer?.cancel();
    super.dispose();
  }

  _PillKind get _desired {
    if (widget.status == SyncStatus.error) return _PillKind.problem;
    if (widget.status == SyncStatus.pending) return _PillKind.waiting;
    if (widget.offline) return _PillKind.offline;
    return _PillKind.hidden;
  }

  void _set(_PillKind kind) {
    if (_shown == kind || !mounted) return;
    setState(() => _shown = kind);
  }

  void _evaluate() {
    final _PillKind desired = _desired;
    switch (desired) {
      case _PillKind.problem:
      case _PillKind.offline:
        _cancelPending();
        _syncedWanted = false;
        _minElapsed = true;
        _set(desired);
      case _PillKind.waiting:
        _syncedWanted = false;
        _syncedTimer?.cancel();
        if (_shown != _PillKind.hidden) {
          // Already on screen (waiting, synced, offline, problem): just
          // change what it says; no timers, so nothing flickers.
          if (_shown != _PillKind.waiting) _startMinVisible();
          _set(_PillKind.waiting);
        } else if (_showTimer == null || !_showTimer!.isActive) {
          _showTimer = Timer(AppSyncStatusBar.showDelay, () {
            if (_desired != _PillKind.waiting) return;
            _startMinVisible();
            _set(_PillKind.waiting);
          });
        }
      case _PillKind.hidden || _PillKind.synced:
        _showTimer?.cancel();
        if (_shown == _PillKind.waiting || _shown == _PillKind.problem) {
          if (_minElapsed) {
            _showSynced();
          } else {
            _syncedWanted = true;
          }
        } else if (_shown == _PillKind.offline) {
          _set(_PillKind.hidden);
        }
    }
  }

  void _startMinVisible() {
    _minElapsed = false;
    _minTimer?.cancel();
    _minTimer = Timer(AppSyncStatusBar.minVisible, () {
      _minElapsed = true;
      if (_syncedWanted && _desired == _PillKind.hidden) {
        _syncedWanted = false;
        _showSynced();
      }
    });
  }

  void _showSynced() {
    _set(_PillKind.synced);
    _syncedTimer?.cancel();
    _syncedTimer = Timer(AppSyncStatusBar.syncedHold, () {
      if (_desired == _PillKind.hidden) _set(_PillKind.hidden);
    });
  }

  void _cancelPending() {
    _showTimer?.cancel();
    _minTimer?.cancel();
    _syncedTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = AppMotion.reduceMotion(context);
    final Widget pill = AnimatedSwitcher(
      duration: reduce ? AppMotion.durationFast : AppMotion.durationBase,
      switchInCurve: AppMotion.easeStandard,
      switchOutCurve: AppMotion.easeExit,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (Widget child, Animation<double> animation) {
        final Widget faded = FadeTransition(opacity: animation, child: child);
        if (reduce) return faded;
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1.5),
            end: Offset.zero,
          ).animate(animation),
          child: faded,
        );
      },
      child: _shown == _PillKind.hidden
          ? const SizedBox(key: ValueKey<String>('none'))
          : _Pill(key: const ValueKey<String>('pill'), kind: _shown),
    );
    final Widget overlay = Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top + AppSpacing.space2,
          left: AppSpacing.space4,
          right: AppSpacing.space4,
        ),
        child: Align(alignment: Alignment.topCenter, child: pill),
      ),
    );
    return Stack(fit: StackFit.passthrough, children: [?widget.child, overlay]);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.kind});

  final _PillKind kind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final (Color fg, IconData icon, String text) = switch (kind) {
      _PillKind.problem => (c.negative, Icons.error_outline, l10n.syncError),
      _PillKind.waiting => (
        c.warning,
        Icons.cloud_upload_outlined,
        l10n.syncWaiting,
      ),
      _PillKind.offline => (c.text, Icons.cloud_off_outlined, l10n.offlineBar),
      _ => (c.positive, Icons.check, l10n.syncDone),
    };
    final bool reduce = AppMotion.reduceMotion(context);
    final Duration d = reduce ? AppMotion.durationFast : AppMotion.durationBase;
    return Semantics(
      liveRegion: true,
      child: AnimatedSize(
        duration: d,
        curve: AppMotion.easeStandard,
        alignment: Alignment.topCenter,
        child: AnimatedContainer(
          key: const Key('appSyncStatusBar'),
          duration: d,
          curve: AppMotion.easeStandard,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space4,
            vertical: AppSpacing.space2,
          ),
          decoration: BoxDecoration(
            color: kind == _PillKind.problem ? c.negativeSoft : c.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
            boxShadow: c.shadowFloat,
          ),
          child: AnimatedSwitcher(
            duration: d,
            switchInCurve: AppMotion.easeStandard,
            switchOutCurve: AppMotion.easeExit,
            layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
              alignment: Alignment.centerLeft,
              children: [
                for (final Widget p in previous) Positioned(left: 0, child: p),
                ?current,
              ],
            ),
            child: Row(
              key: ValueKey<_PillKind>(kind),
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSizing.iconSmall, color: fg),
                const SizedBox(width: AppSpacing.space2),
                Flexible(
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
        ),
      ),
    );
  }
}
