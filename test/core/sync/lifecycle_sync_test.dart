import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/sync/lifecycle_sync.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/core/util/clock.dart';

/// Exercises [LifecycleSync] against a real [SyncEngine] + [FakeRemoteStore]
/// rather than mocks: `SyncEngine.pullAll` is an extension method (see
/// `sync_engine_remote.dart`), which a `Mock`-based double can't intercept
/// (calling it on a mock runs the real extension body against fields the
/// mock doesn't have). Driving the real engine also better matches how
/// `SessionCubit` actually wires this up.
void main() {
  // AppLifecycleListener/WidgetsBindingObserver registration needs a
  // Flutter binding even though these are plain `test()`s with nothing to
  // pump — see drift_attachments_repository_test.dart for the same need.
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeRemoteStore remote;
  late SyncEngine engine;
  late LifecycleSync lifecycleSync;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
    remote = FakeRemoteStore();
    engine = SyncEngine(db, remote, FixedClock(now));
    lifecycleSync = LifecycleSync(engine, remote);
  });

  tearDown(() async {
    lifecycleSync.stop();
    await engine.stop();
    await db.close();
  });

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> resume() async {
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    await settle();
  }

  int pullSinceCount() =>
      remote.calls.where((c) => c.startsWith('pullSince:')).length;
  int ensureConnectedCount() =>
      remote.calls.where((c) => c == 'ensureConnected').length;

  test('does nothing while the engine has not started', () async {
    lifecycleSync.start();
    await settle();
    expect(remote.calls, isEmpty);

    await resume();
    expect(remote.calls, isEmpty);
  });

  group('once the engine is started', () {
    setUp(() async {
      await engine.start('p1');
      // Drop the calls `engine.start()` itself already made so each test
      // below only sees what `LifecycleSync` triggers.
      remote.calls.clear();
    });

    test('start() runs one resync pass immediately, pulling every synced '
        'table and reconnecting the remote', () async {
      lifecycleSync.start();
      await settle();

      expect(pullSinceCount(), SyncEngine.syncedTables.length);
      expect(ensureConnectedCount(), 1);
    });

    test(
      'addResumeHook runs the hook on start() and on every resume',
      () async {
        var calls = 0;
        lifecycleSync.addResumeHook(() async => calls++);

        lifecycleSync.start();
        await settle();
        expect(calls, 1);

        await resume();
        expect(calls, 2);
      },
    );

    test('a resumed transition runs another resync pass', () async {
      lifecycleSync.start();
      await settle();
      remote.calls.clear();

      await resume();

      expect(pullSinceCount(), SyncEngine.syncedTables.length);
      expect(ensureConnectedCount(), 1);
    });

    test('stop() unregisters: a later resumed does nothing', () async {
      lifecycleSync.start();
      await settle();
      lifecycleSync.stop();
      remote.calls.clear();

      await resume();

      expect(remote.calls, isEmpty);
    });

    test('once the engine itself stops, a resumed transition no longer '
        'resyncs', () async {
      lifecycleSync.start();
      await settle();
      await engine.stop();
      remote.calls.clear();

      await resume();

      expect(remote.calls, isEmpty);
    });
  });

  test('isStarted reflects start()/stop()', () {
    expect(lifecycleSync.isStarted, isFalse);

    lifecycleSync.start();
    expect(lifecycleSync.isStarted, isTrue);

    lifecycleSync.stop();
    expect(lifecycleSync.isStarted, isFalse);
  });

  test(
    'start() is idempotent: a second call does not double the observer',
    () async {
      lifecycleSync.start();
      lifecycleSync.start();
      await engine.start('p1');
      remote.calls.clear();

      await resume();

      // If `start()` had registered the observer twice, this would be
      // double every count.
      expect(pullSinceCount(), SyncEngine.syncedTables.length);
      expect(ensureConnectedCount(), 1);
    },
  );

  group('offline', () {
    test('engine.start() survives a failed first pull and still '
        'subscribes and drains', () async {
      remote.pullError = Exception('Failed host lookup');

      await engine.start('p1');

      expect(engine.isStarted, isTrue);
      expect(
        remote.calls.where((c) => c.startsWith('pullSince:')),
        hasLength(1),
      );
    });

    test('a resume while offline swallows the pull failure and still runs '
        'the reconnect and resume hooks', () async {
      await engine.start('p1');
      var hookRuns = 0;
      lifecycleSync.addResumeHook(() async => hookRuns++);
      remote.pullError = Exception('Failed host lookup');
      remote.calls.clear();

      lifecycleSync.start();
      await settle();
      await resume();

      expect(ensureConnectedCount(), 2);
      expect(hookRuns, 2);
    });

    test('a failing resume hook does not stop the next one', () async {
      await engine.start('p1');
      var secondRan = false;
      lifecycleSync
        ..addResumeHook(() async => throw StateError('boom'))
        ..addResumeHook(() async => secondRan = true);

      lifecycleSync.start();
      await settle();

      expect(secondRan, isTrue);
    });
  });

  test(
    'resume hooks run without a sync session, with no network step',
    () async {
      var hookRuns = 0;
      lifecycleSync.addResumeHook(() async => hookRuns++);

      lifecycleSync.start();
      await settle();
      await resume();

      expect(hookRuns, 2);
      expect(remote.calls, isEmpty);
    },
  );
}
