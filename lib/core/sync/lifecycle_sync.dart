import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import 'remote_store.dart';
import 'sync_engine.dart';

/// Re-syncs when the app comes back to the foreground.
///
/// Observed on device: after the app was interrupted (backgrounded, or
/// briefly covered by another app), the realtime channel can drop without
/// [SyncEngine] noticing — a `closed`/`channelError`/`timedOut` channel
/// with no active reconnect in flight (see `RealtimeChannelManager`) simply
/// stops delivering changes until something kicks it. This class is that
/// kick: on every `resumed` transition (and once when [start] itself
/// runs, covering the case where sync starts while already foregrounded)
/// it re-pulls everything for the active partnership, drains the outbox in
/// case a `Timer` was frozen while backgrounded, and asks the
/// [RemoteStore] to reconnect its realtime channel if it isn't already.
///
/// `SessionCubit` calls [start] right after `SyncEngine.start` and [stop]
/// alongside `SyncEngine.stop`. In a guest space it runs without a sync
/// session, for the resume hooks only.
@lazySingleton
class LifecycleSync with WidgetsBindingObserver {
  LifecycleSync(this._syncEngine, this._remote);

  final SyncEngine _syncEngine;
  final RemoteStore _remote;

  final List<Future<void> Function()> _resumeHooks = [];

  bool _observing = false;

  /// Registers [hook] to run every time [_resync] runs (app resume, and
  /// once when [start] itself runs). Used by `RecurringMaterializer` so
  /// rules due while the app was backgrounded are caught on foreground
  /// too. Hooks are never removed; call at most once per hook instance.
  void addResumeHook(Future<void> Function() hook) {
    _resumeHooks.add(hook);
  }

  /// Whether [start] has been called and [stop] hasn't since.
  bool get isStarted => _observing;

  /// Registers this as a [WidgetsBindingObserver] and runs one resync pass
  /// immediately. Idempotent: a second call while already started does
  /// nothing.
  void start() {
    if (_observing) return;
    _observing = true;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_resync());
  }

  /// Unregisters the observer. Does not touch [SyncEngine] or
  /// [RemoteStore] state.
  void stop() {
    if (!_observing) return;
    _observing = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_resync());
    }
  }

  Future<void> _resync() async {
    final partnershipId = _syncEngine.isStarted
        ? _syncEngine.activePartnershipId
        : null;
    // The network steps need a sync session; the hooks are local and also
    // run without one (a guest space).
    if (partnershipId != null) {
      await _syncEngine.pullAllSafely(partnershipId);
      await _guard('drain', _syncEngine.drain);
      await _guard('reconnect', _remote.ensureConnected);
    }
    for (final hook in List.of(_resumeHooks)) {
      await _guard('resume hook', hook);
    }
  }

  /// Runs one resume step so that its failure (usually no network) is
  /// logged and the remaining steps still run, instead of an unhandled
  /// error from the unawaited [_resync].
  Future<void> _guard(String step, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      debugPrint('LifecycleSync: $step failed: $e');
    }
  }
}
