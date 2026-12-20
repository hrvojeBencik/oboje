import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/root_navigator.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../data/phone_sync/phone_calendar_sync_service.dart';
import '../domain/phone_sync/phone_export_status.dart';

/// Shows "“Dinner” was deleted in your phone calendar · Undo" wherever the
/// user is, each time the phone calendar sync deletes an Oboje event
/// because its copy was deleted in the phone. Undo brings the event back
/// for both partners; the sync then adds its copy again.
///
/// Started before `runApp`, so a deletion found by the first pull can come
/// before there is anywhere to show it: deletions wait in a queue until the
/// app has drawn its navigator and no sheet or dialog is open (a snack bar
/// would sit under it), then show one after another.
@lazySingleton
class PhoneDeletionToasts {
  PhoneDeletionToasts(this._rootNavigator, this._sync);

  final RootNavigator _rootNavigator;
  final PhoneCalendarSyncService _sync;

  /// Long enough to read the title and reach Undo.
  static const Duration showFor = Duration(seconds: 8);

  StreamSubscription<PhoneCalendarDeletion>? _sub;
  final Queue<PhoneCalendarDeletion> _queue = Queue<PhoneCalendarDeletion>();
  bool _draining = false;

  /// Whether it follows the sync's deletions ([start]ed, not [stop]ped).
  @visibleForTesting
  bool get isRunning => _sub != null;

  void start() {
    _sub ??= _sync.deletions.listen(_enqueue);
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    _queue.clear();
  }

  void _enqueue(PhoneCalendarDeletion deletion) {
    _queue.add(deletion);
    if (!_draining) unawaited(_drain());
  }

  Future<void> _drain() async {
    _draining = true;
    try {
      while (_queue.isNotEmpty && _sub != null) {
        if (!await _ready()) return;
        final BuildContext? context = _rootNavigator.overlayContext;
        if (context == null || !context.mounted || _queue.isEmpty) continue;
        await _show(context, _queue.removeFirst());
      }
    } finally {
      _draining = false;
    }
  }

  /// Completes with true once the navigator exists and no popup is open;
  /// false when stopped meanwhile.
  Future<bool> _ready() async {
    while (_sub != null) {
      final BuildContext? context = _rootNavigator.overlayContext;
      if (context == null || !context.mounted) {
        // The next frame the app draws anyway (never forces one).
        final Completer<void> drawn = Completer<void>();
        WidgetsBinding.instance.addPostFrameCallback((_) => drawn.complete());
        await drawn.future;
        continue;
      }
      await _rootNavigator.observer.whenNoPopup();
      final BuildContext? after = _rootNavigator.overlayContext;
      if (after != null && after.mounted) return _sub != null;
    }
    return false;
  }

  /// Shows [deletion] and completes when its snack bar has closed.
  Future<void> _show(BuildContext context, PhoneCalendarDeletion deletion) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            duration: showFor,
            // With an action a snack bar stays until dismissed unless told
            // otherwise; this one goes after [showFor], so the next can come.
            persist: false,
            content: AppSnackBarContent(
              message: l10n.phoneExportDeletedInPhone(deletion.title),
            ),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => unawaited(_sync.undoDeletion(deletion.eventId)),
            ),
          ),
        )
        .closed;
  }
}
