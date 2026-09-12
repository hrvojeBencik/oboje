import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show RealtimeSubscribeStatus;
import 'package:twogether_app/core/sync/realtime_channel_manager.dart';

/// A fake channel is just an id; the manager never inspects it, only
/// passes it back to [subscribe] / [removeChannel].
typedef _FakeChannel = int;

void main() {
  late int nextChannelId;
  late List<_FakeChannel> created;
  late List<_FakeChannel> removed;
  late Map<_FakeChannel, RealtimeStatusCallback> callbacks;
  late List<int> backoffAttempts;
  late RealtimeChannelManager<_FakeChannel> manager;

  void fireStatus(
    _FakeChannel channel,
    RealtimeSubscribeStatus status, [
    Object? error,
  ]) {
    callbacks[channel]!(status, error);
  }

  setUp(() {
    nextChannelId = 0;
    created = [];
    removed = [];
    callbacks = {};
    backoffAttempts = [];

    manager = RealtimeChannelManager<_FakeChannel>(
      createChannel: () {
        final id = nextChannelId++;
        created.add(id);
        return id;
      },
      subscribe: (channel, callback) => callbacks[channel] = callback,
      removeChannel: (channel) async => removed.add(channel),
      // A zero backoff (but still real attempt-tracking) so tests don't
      // wait out real delays; the sequence of attempt numbers passed in is
      // exactly what proves a `subscribed` status resets the backoff.
      backoff: (attempt) {
        backoffAttempts.add(attempt);
        return Duration.zero;
      },
    );
  });

  test('start creates and subscribes exactly one channel', () {
    manager.start();

    expect(created, [0]);
    expect(callbacks.keys, [0]);
    expect(removed, isEmpty);
  });

  test('start is idempotent', () {
    manager.start();
    manager.start();

    expect(created, [0]);
  });

  test('a channelError removes the failed channel and schedules a reconnect '
      'that creates a fresh one', () async {
    manager.start();

    fireStatus(0, RealtimeSubscribeStatus.channelError, Exception('boom'));

    expect(removed, [0]);
    expect(manager.reconnectScheduledForTest, isTrue);
    expect(backoffAttempts, [1]);

    // Let the (zero-duration) backoff timer fire.
    await Future<void>.delayed(Duration.zero);

    expect(created, [0, 1]);
    expect(callbacks.keys, contains(1));
    expect(manager.reconnectScheduledForTest, isFalse);
  });

  test('closed and timedOut also trigger a reconnect', () async {
    manager.start();
    fireStatus(0, RealtimeSubscribeStatus.closed);
    await Future<void>.delayed(Duration.zero);
    expect(created, [0, 1]);

    fireStatus(1, RealtimeSubscribeStatus.timedOut);
    await Future<void>.delayed(Duration.zero);
    expect(created, [0, 1, 2]);
  });

  test('consecutive failures climb the backoff attempt counter; a subscribed '
      'status in between resets it back to the first step', () async {
    manager.start();

    fireStatus(0, RealtimeSubscribeStatus.channelError);
    await Future<void>.delayed(Duration.zero); // -> channel 1
    fireStatus(1, RealtimeSubscribeStatus.channelError);
    await Future<void>.delayed(Duration.zero); // -> channel 2
    expect(backoffAttempts, [1, 2]);

    fireStatus(2, RealtimeSubscribeStatus.subscribed);
    expect(manager.consecutiveFailuresForTest, 0);

    fireStatus(2, RealtimeSubscribeStatus.channelError);
    expect(backoffAttempts, [1, 2, 1]);
  });

  test(
    'a status callback from a channel already superseded is ignored',
    () async {
      manager.start();
      fireStatus(0, RealtimeSubscribeStatus.channelError);
      await Future<void>.delayed(Duration.zero); // -> channel 1

      // Late callback from the old (already removed) channel 0.
      fireStatus(0, RealtimeSubscribeStatus.closed);

      expect(created, [0, 1]);
      expect(backoffAttempts, [1]);
    },
  );

  test(
    'stop removes the current channel and cancels any pending reconnect',
    () async {
      manager.start();
      fireStatus(0, RealtimeSubscribeStatus.channelError);
      expect(manager.reconnectScheduledForTest, isTrue);

      await manager.stop();

      expect(removed, [0]);
      expect(manager.reconnectScheduledForTest, isFalse);

      // The (already-scheduled, zero-duration) timer firing after stop()
      // must not create a new channel.
      await Future<void>.delayed(Duration.zero);
      expect(created, [0]);
    },
  );

  test('no reconnect after the last listener cancels', () async {
    manager.start();
    await manager.stop();

    // A late status callback arriving after stop() (e.g. the removed
    // channel's own `closed` event) must not resurrect the manager.
    fireStatus(0, RealtimeSubscribeStatus.channelError);
    await Future<void>.delayed(Duration.zero);

    expect(created, [0]);
    expect(manager.reconnectScheduledForTest, isFalse);
  });

  test('ensureConnected reconnects immediately, skipping a pending backoff, '
      'when not currently subscribed', () async {
    manager.start();
    fireStatus(0, RealtimeSubscribeStatus.channelError);
    expect(manager.reconnectScheduledForTest, isTrue);

    await manager.ensureConnected();

    expect(removed, [0]);
    expect(created, [0, 1]);
    expect(manager.reconnectScheduledForTest, isFalse);
  });

  test('ensureConnected does nothing while already subscribed', () async {
    manager.start();
    fireStatus(0, RealtimeSubscribeStatus.subscribed);

    await manager.ensureConnected();

    expect(created, [0]);
    expect(removed, isEmpty);
  });

  test('ensureConnected does nothing before start / after stop', () async {
    await manager.ensureConnected();
    expect(created, isEmpty);

    manager.start();
    await manager.stop();
    await manager.ensureConnected();
    expect(created, [0]);
  });
}
