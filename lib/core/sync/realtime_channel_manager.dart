import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show RealtimeSubscribeStatus;

/// Callback shape `RealtimeChannel.subscribe` takes: the new status, and
/// (for `channelError`) the error that caused it.
typedef RealtimeStatusCallback = void Function(
  RealtimeSubscribeStatus status,
  Object? error,
);

/// Backoff delay before the [attempt]-th consecutive reconnect (1-based):
/// 1s, 2s, 4s, 8s, 16s, then capped at 30s.
Duration defaultRealtimeBackoff(int attempt) {
  final uncapped = 1 << (attempt - 1).clamp(0, 30);
  return Duration(seconds: uncapped > 30 ? 30 : uncapped);
}

/// Keeps a realtime channel subscribed for as long as something wants it:
/// creates a channel, subscribes with a status callback, and — because a
/// bare `channel.subscribe()` with no callback never recovers from a
/// `closed`/`channelError`/`timedOut` channel (the bug this exists to fix,
/// see `SupabaseRemoteStore.changes` — a backgrounded app's socket can drop
/// silently and stop receiving realtime changes until a full restart) —
/// removes the failed channel and creates + subscribes a fresh one after an
/// exponential backoff. A `subscribed` status resets the backoff back to
/// its first step.
///
/// Generic over the channel type `C` so reconnect behavior can be unit
/// tested against a fake channel/factory instead of a real
/// `RealtimeChannel`, whose constructor needs a live socket. [createChannel]
/// must return a fresh, not-yet-subscribed channel every call — a
/// `RealtimeChannel` instance can only be subscribed once.
class RealtimeChannelManager<C> {
  RealtimeChannelManager({
    required this._createChannel,
    required this._subscribe,
    required this._removeChannel,
    this._backoff = defaultRealtimeBackoff,
  });

  final C Function() _createChannel;
  final void Function(C channel, RealtimeStatusCallback callback) _subscribe;
  final Future<void> Function(C channel) _removeChannel;
  final Duration Function(int attempt) _backoff;

  C? _channel;
  Timer? _reconnectTimer;
  int _consecutiveFailures = 0;
  bool _connected = false;
  bool _active = false;

  /// Number of reconnect attempts since the last `subscribed` status (or
  /// since [start], if none yet). Exposed for tests to confirm a
  /// `subscribed` status resets the backoff instead of it climbing forever.
  @visibleForTesting
  int get consecutiveFailuresForTest => _consecutiveFailures;

  /// Whether a reconnect is currently waiting on its backoff timer.
  @visibleForTesting
  bool get reconnectScheduledForTest => _reconnectTimer != null;

  /// Creates and subscribes the first channel. Idempotent while already
  /// started.
  void start() {
    if (_active) return;
    _active = true;
    _subscribeNew();
  }

  /// Tears down the current channel and cancels any pending reconnect.
  /// After this, no status callback schedules a reconnect. Call when the
  /// last listener of the owning stream cancels.
  Future<void> stop() async {
    _active = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final channel = _channel;
    _channel = null;
    if (channel != null) await _removeChannel(channel);
  }

  /// Reconnects right away, skipping any backoff still in progress, unless
  /// the channel already reports `subscribed`. Called by `LifecycleSync`
  /// after the app resumes, in case the channel silently dropped while
  /// backgrounded — see `SupabaseRemoteStore.ensureConnected`.
  Future<void> ensureConnected() async {
    if (!_active || _connected) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final stale = _channel;
    _channel = null;
    _subscribeNew();
    if (stale != null) await _removeChannel(stale);
  }

  void _subscribeNew() {
    final channel = _createChannel();
    _channel = channel;
    _subscribe(channel, (status, error) => _onStatus(channel, status, error));
  }

  void _onStatus(C channel, RealtimeSubscribeStatus status, Object? error) {
    debugPrint(
      'RealtimeChannelManager: channel status=$status'
      '${error != null ? ' error=$error' : ''}',
    );
    // Ignore callbacks from a channel already superseded (e.g. `closed`
    // firing as a side effect of `removeChannel` on the previous one) or
    // arriving after `stop()`.
    if (!_active || !identical(channel, _channel)) return;

    switch (status) {
      case RealtimeSubscribeStatus.subscribed:
        _connected = true;
        _consecutiveFailures = 0;
      case RealtimeSubscribeStatus.closed:
      case RealtimeSubscribeStatus.channelError:
      case RealtimeSubscribeStatus.timedOut:
        _connected = false;
        _scheduleReconnect(channel);
    }
  }

  void _scheduleReconnect(C failedChannel) {
    _reconnectTimer?.cancel();
    _consecutiveFailures++;
    final delay = _backoff(_consecutiveFailures);
    _channel = null;
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      if (_active) _subscribeNew();
    });
    unawaited(_removeChannel(failedChannel));
  }
}
