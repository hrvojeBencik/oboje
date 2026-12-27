import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/sync/lifecycle_sync.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/attachments/data/attachment_uploader.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/calendar/data/reminder_scheduler.dart';
import 'package:oboje_app/features/finance/data/export_transactions_service.dart';
import 'package:oboje_app/features/finance/data/purchase_to_expense_bridge.dart';
import 'package:oboje_app/features/finance/data/recurring_materializer.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';

import 'guest_rows.dart';

class _Auth extends Mock implements AuthRepository {}

class _Profiles extends Mock implements ProfileRepository {}

class _Partnerships extends Mock implements PartnershipRepository {}

class _Uploader extends Mock implements AttachmentUploader {}

class _Lifecycle extends Mock implements LifecycleSync {}

class _Materializer extends Mock implements RecurringMaterializer {}

class _Bridge extends Mock implements PurchaseToExpenseBridge {}

class _Reminders extends Mock implements ReminderScheduler {}

class _PhoneSync extends Mock implements PhoneCalendarSyncService {}

class _Exports extends Mock implements ExportTransactionsService {}

/// Records what the cubit does with sync; everything else is irrelevant.
class _Engine extends Mock implements SyncEngine {}

Future<void> _flush() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  const AuthUser user = AuthUser(id: 'real', email: 'a@oboje.test');
  const Profile profile = Profile(userId: 'real', displayName: 'Mia');

  Partnership space({
    String currency = 'EUR',
    String? user2,
    String user1 = 'real',
  }) => Partnership(
    id: 'host',
    user1Id: user1,
    user2Id: user2,
    inviteCode: 'ABC234',
    inviteExpiresAt: DateTime.utc(2027),
    status: user2 == null
        ? PartnershipStatus.pending
        : PartnershipStatus.active,
    currency: currency,
  );

  late AppDatabase db;
  late FakeRemoteStore remote;
  late GuestSpaceService guest;
  late CurrentPartnership current;
  late _Auth auth;
  late _Profiles profiles;
  late _Partnerships partnerships;
  late _Engine engine;
  late _Uploader uploader;
  late _Lifecycle lifecycle;
  late _Materializer materializer;
  late _Bridge bridge;
  late _Reminders reminders;
  late _PhoneSync phoneSync;
  late _Exports exports;
  late StreamController<AuthUser?> authChanges;
  late StreamController<Partnership?> spaces;
  late List<(String, Map<String, Object?>?)> signals;
  SessionCubit? cubit;

  setUp(() {
    db = AppDatabase.forTesting();
    remote = FakeRemoteStore();
    guest = GuestSpaceService(db, remote, MemoryHintStore(), SystemClock());
    current = CurrentPartnership();
    auth = _Auth();
    profiles = _Profiles();
    partnerships = _Partnerships();
    engine = _Engine();
    uploader = _Uploader();
    lifecycle = _Lifecycle();
    materializer = _Materializer();
    bridge = _Bridge();
    reminders = _Reminders();
    phoneSync = _PhoneSync();
    exports = _Exports();
    authChanges = StreamController<AuthUser?>();
    spaces = StreamController<Partnership?>.broadcast();
    signals = <(String, Map<String, Object?>?)>[];
    Analytics.debugRecorder = (signal) =>
        signals.add((signal.type, signal.props));

    when(() => auth.authState).thenAnswer((_) => authChanges.stream);
    when(() => profiles.watchMine())
        .thenAnswer((_) => Stream<Profile?>.value(profile));
    when(() => profiles.getMine()).thenAnswer((_) async => profile);
    when(() => profiles.watchUser(any()))
        .thenAnswer((_) => const Stream<Profile?>.empty());
    when(() => partnerships.watchCurrent()).thenAnswer((_) => spaces.stream);
    when(() => partnerships.create(currency: any(named: 'currency')))
        .thenAnswer((_) async => space());
    when(() => partnerships.setMonthlyBudget(any())).thenAnswer((_) async {});
    when(() => engine.start(any())).thenAnswer((_) async {});
    when(() => engine.stop()).thenAnswer((_) async {});
    when(() => uploader.stop()).thenAnswer((_) async {});
    when(() => materializer.run()).thenAnswer((_) async => 0);
    when(() => bridge.close()).thenAnswer((_) async {});
    when(() => reminders.stop()).thenAnswer((_) async {});
    when(() => exports.pruneTempExports()).thenAnswer((_) async {});
    when(() => phoneSync.removeAll(signOut: any(named: 'signOut')))
        .thenAnswer((_) async {});
  });

  tearDown(() async {
    await cubit?.close();
    cubit = null;
    Analytics.debugRecorder = null;
    await db.close();
  });

  SessionCubit build() => cubit = SessionCubit(
    auth,
    profiles,
    partnerships,
    engine,
    db,
    current,
    uploader,
    lifecycle,
    materializer,
    bridge,
    reminders,
    phoneSync,
    exports,
    guest,
  )..start();

  Iterable<Map<String, Object?>?> tracked(String type) =>
      signals.where((s) => s.$1 == type).map((s) => s.$2);

  /// Signed out, then in a guest space with a row in every table.
  Future<SessionCubit> asGuest({bool data = true}) async {
    final SessionCubit c = build();
    authChanges.add(null);
    await _flush();
    await c.startGuest();
    // The default currency depends on the test machine's region.
    await guest.setCurrency('EUR');
    if (data) await seedGuestRows(db, (await guest.current())!);
    return c;
  }

  Future<void> signIn([Partnership? partnership]) async {
    authChanges.add(user);
    await _flush();
    spaces.add(partnership);
    await _flush();
  }

  /// What the server holds for an account that used its space.
  Future<void> serverHasData() => remote.upsert('lists', {
    'id': 'theirs',
    'partnership_id': 'host',
    'updated_at': guestT.toIso8601String(),
    'deleted_at': null,
  });

  group('without an account', () {
    test('startGuest enters ready with local services only', () async {
      final SessionCubit c = await asGuest(data: false);

      final SessionReady state = c.state as SessionReady;
      expect(state.isGuest, isTrue);
      expect(state.isSolo, isTrue);
      expect(current.isGuest, isTrue);
      expect(current.userId, state.user.id);
      expect(c.isOffline, isFalse);
      verify(() => lifecycle.start()).called(1);
      verify(() => reminders.start()).called(1);
      verify(() => lifecycle.addResumeHook(any())).called(2);
      verify(() => materializer.run()).called(1);
      verifyNever(() => engine.start(any()));
      verifyNever(() => uploader.start());
      verifyNever(() => partnerships.watchCurrent());
      verifyNever(() => profiles.watchMine());
      expect(tracked('guest.started'), hasLength(1));
    });

    test('calls in quick succession start one space', () async {
      final SessionCubit c = build();
      authChanges.add(null);
      await _flush();

      await Future.wait([c.startGuest(), c.startGuest()]);
      await c.startGuest();

      expect(await db.select(db.partnerships).get(), hasLength(1));
      expect(tracked('guest.started'), hasLength(1));
    });

    test('nothing happens before signedOut', () async {
      final SessionCubit c = build();
      await c.startGuest();
      expect(c.state, const SessionState.loading());
      expect(await guest.current(), isNull);
    });

    test(
      'a restart resumes the space, also with auth saying null twice',
      () async {
        await asGuest();
        final String id = (await guest.current())!.user.id;
        await cubit!.close();
        authChanges = StreamController<AuthUser?>();
        current.clear();

        final SessionCubit c = build();
        authChanges
          ..add(null)
          ..add(null);
        await _flush();
        authChanges.add(null);
        await _flush();

        expect((c.state as SessionReady).user.id, id);
        expect(current.isGuest, isTrue);
        expect(await db.select(db.lists).get(), hasLength(1));
      },
    );

    test('kept unsynced changes block starting a guest space', () async {
      await db.outboxDao.enqueue(
        tableName: 'lists',
        rowId: 'l',
        op: OutboxOp.upsert,
        payload: {'id': 'l'},
      );
      final SessionCubit c = build();
      authChanges.add(null);
      await _flush();

      expect(c.state, const SessionState.signedOut(canStartGuest: false));
      await c.startGuest();
      expect(await guest.current(), isNull);
      expect(await db.outboxDao.pendingCount(), 1);
    });

    test('eraseGuest wipes and signs out', () async {
      final SessionCubit c = await asGuest();

      await c.eraseGuest();

      expect(c.state, const SessionState.signedOut());
      expect(current.isActive, isFalse);
      expect(current.isGuest, isFalse);
      expect(await db.select(db.syncState).get(), isEmpty);
      expect(await db.select(db.lists).get(), isEmpty);
      verify(() => phoneSync.removeAll(signOut: true)).called(2);
      expect(tracked('guest.erased'), hasLength(1));
    });
  });

  group('signing in', () {
    test('a new account takes everything over without asking, with the '
        "guest's currency and budget", () async {
      final SessionCubit c = await asGuest();
      await guest.setCurrency('CHF');
      await guest.setMonthlyBudget(7000);
      final List<SessionState> states = <SessionState>[];
      c.stream.listen(states.add);

      await signIn();
      verify(() => partnerships.create(currency: 'CHF')).called(1);
      expect(current.isActive, isFalse);
      spaces.add(space(currency: 'CHF'));
      await _flush();

      expect(states.first, const SessionState.settingUp(user));
      expect(states.whereType<SessionGuestData>(), isEmpty);
      expect(c.state, isA<SessionInvite>());
      expect(current.isGuest, isFalse);
      expect(current.monthlyBudgetCents, 7000);
      verify(() => partnerships.setMonthlyBudget(7000)).called(1);
      verify(() => engine.start('host')).called(1);
      expect(await db.syncStateDao.guestUserId(), isNull);
      expect((await db.select(db.lists).getSingle()).createdBy, 'real');
      expect(tracked('guest.converted'), [
        {'account': 'new', 'data': 'brought'},
      ]);
    });

    test('an app kill between creating the space and moving the data still '
        'counts as new', () async {
      await asGuest();

      final SessionCubit c = cubit!;
      await signIn(space());

      expect(c.state, isA<SessionReady>());
      verifyNever(() => partnerships.create(currency: any(named: 'currency')));
      expect(tracked('guest.converted'), [
        {'account': 'new', 'data': 'brought'},
      ]);
    });

    test('a restart while signed in does not wipe the guest data', () async {
      await asGuest();
      await cubit!.close();
      authChanges = StreamController<AuthUser?>();

      final SessionCubit c = build();
      await signIn(space());

      expect(c.state, isA<SessionReady>());
      expect((await db.select(db.lists).getSingle()).partnershipId, 'host');
    });

    for (final bool bring in [true, false]) {
      test('an account with a space asks; bring: $bring', () async {
        await serverHasData();
        final SessionCubit c = await asGuest();
        await guest.setMonthlyBudget(7000);

        await signIn(space());
        expect(
          c.state,
          SessionState.guestData(user, space(), moneyStays: false),
        );
        verifyNever(() => engine.start(any()));
        expect(current.isActive, isFalse);
        // The stream re-emits while the question is open.
        spaces.add(space());
        await _flush();
        expect(await db.syncStateDao.guestUserId(), isNotNull);

        await Future.wait([
          c.resolveGuestData(bring: bring),
          c.resolveGuestData(bring: bring),
        ]);
        await _flush();

        expect(c.state, SessionState.ready(user, space()));
        verify(() => engine.start('host')).called(1);
        verifyNever(() => partnerships.setMonthlyBudget(any()));
        expect(await db.syncStateDao.guestUserId(), isNull);
        expect(await db.syncStateDao.ownerUserId(), 'real');
        expect(await db.select(db.lists).get(), hasLength(bring ? 1 : 0));
        expect(tracked('guest.converted'), [
          {'account': 'existing', 'data': bring ? 'brought' : 'left'},
        ]);
      });
    }

    test('money in another currency is asked about', () async {
      final SessionCubit c = await asGuest();

      await signIn(space(currency: 'USD'));

      expect(
        c.state,
        SessionState.guestData(user, space(currency: 'USD'), moneyStays: true),
      );
    });

    test('an empty guest space is dropped without asking', () async {
      await serverHasData();
      final SessionCubit c = await asGuest(data: false);

      await signIn(space());

      expect(c.state, SessionState.ready(user, space()));
      expect(await db.syncStateDao.guestUserId(), isNull);
      expect(await db.select(db.categories).get(), isEmpty);
      expect(await db.outboxDao.pendingCount(), 0);
      expect(tracked('guest.converted'), [
        {'account': 'existing', 'data': 'none'},
      ]);
    });

    test('a network failure goes offline and the retry finishes it', () async {
      final SessionCubit c = await asGuest();
      remote.pullError = Exception('offline');

      await signIn(space());
      expect(c.state, const SessionState.offline(user));
      expect(c.isOffline, isTrue);
      expect(await db.syncStateDao.guestUserId(), isNotNull);
      verifyNever(() => engine.start(any()));

      remote.pullError = null;
      c.retry();
      await _flush();

      expect(c.state, SessionState.ready(user, space()));
      expect(c.isOffline, isFalse);
      expect(await db.syncStateDao.guestUserId(), isNull);
      verify(() => engine.start('host')).called(1);
    });

    test('a space that never answers turns the splash into offline', () async {
      final Duration saved = SessionCubit.remoteTimeout;
      SessionCubit.remoteTimeout = const Duration(milliseconds: 20);
      addTearDown(() => SessionCubit.remoteTimeout = saved);
      final SessionCubit c = await asGuest();

      authChanges.add(user);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(c.state, const SessionState.offline(user));
      expect(c.canCancelGuestSignIn, isTrue);

      spaces.add(space());
      await _flush();
      expect(c.state, isA<SessionReady>());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(c.state, isA<SessionReady>());
    });

    test('the budget waits for the network with the rest', () async {
      final SessionCubit c = await asGuest();
      await guest.setMonthlyBudget(7000);
      when(() => partnerships.setMonthlyBudget(any()))
          .thenThrow(const PairingFailure('offline'));

      await signIn(space());
      expect(c.state, const SessionState.offline(user));
      expect(await db.syncStateDao.guestUserId(), isNotNull);

      when(() => partnerships.setMonthlyBudget(any())).thenAnswer((_) async {});
      c.retry();
      await _flush();
      expect(c.state, isA<SessionReady>());
      expect(current.monthlyBudgetCents, 7000);
    });

    test('an answer counts only for the space it was given for', () async {
      await serverHasData();
      final SessionCubit c = await asGuest();
      await signIn(space());
      expect(c.state, isA<SessionGuestData>());
      remote.pullError = Exception('offline');
      await c.resolveGuestData(bring: true);
      await _flush();
      expect(c.state, const SessionState.offline(user));

      // Meanwhile the account joined someone's space on another phone.
      remote.pullError = null;
      final Partnership shared = space(
        user1: 'partner',
        user2: 'real',
      ).copyWith(id: 'other');
      spaces.add(shared);
      await _flush();

      expect(c.state, SessionState.guestData(user, shared, moneyStays: false));
      expect(await db.syncStateDao.guestUserId(), isNotNull);
    });

    test('cancelling signs out and returns to the guest space', () async {
      when(() => auth.signOut()).thenAnswer((_) async => authChanges.add(null));
      await serverHasData();
      final SessionCubit c = await asGuest();
      expect(c.canCancelGuestSignIn, isFalse);
      await signIn(space());
      expect(c.canCancelGuestSignIn, isTrue);

      await c.cancelGuestSignIn();
      await _flush();

      expect((c.state as SessionReady).isGuest, isTrue);
      expect(c.canCancelGuestSignIn, isFalse);
      expect(await db.select(db.lists).get(), hasLength(1));

      // Nothing to cancel any more: the session is left alone.
      await signIn(space());
      await c.resolveGuestData(bring: true);
      await _flush();
      await c.cancelGuestSignIn();
      verify(() => auth.signOut()).called(1);
    });

    test('no answer at all turns the splash into offline', () async {
      final Duration saved = SessionCubit.remoteTimeout;
      SessionCubit.remoteTimeout = const Duration(milliseconds: 20);
      addTearDown(() => SessionCubit.remoteTimeout = saved);
      when(() => profiles.watchMine())
          .thenAnswer((_) => const Stream<Profile?>.empty());
      final SessionCubit c = await asGuest();

      authChanges.add(user);
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(c.state, const SessionState.offline(user));
      expect(await db.select(db.lists).get(), hasLength(1));
    });

    test(
      'a session that ends before the answer goes back to the guest space',
      () async {
        await serverHasData();
        final SessionCubit c = await asGuest();
        final String id = (await guest.current())!.user.id;
        await signIn(space());
        expect(c.state, isA<SessionGuestData>());

        authChanges.add(null);
        await _flush();

        expect((c.state as SessionReady).user.id, id);
        expect(current.isGuest, isTrue);
        expect(await db.select(db.lists).get(), hasLength(1));

        await signIn(space());
        expect(c.state, isA<SessionGuestData>());
      },
    );
  });

  test('guest data reaches the server through the real sync engine', () async {
    final SyncEngine sync = SyncEngine(db, remote, SystemClock());
    final SessionCubit c = cubit = SessionCubit(
      auth,
      profiles,
      partnerships,
      sync,
      db,
      current,
      uploader,
      lifecycle,
      materializer,
      bridge,
      reminders,
      phoneSync,
      exports,
      guest,
    )..start();
    authChanges.add(null);
    await _flush();
    await c.startGuest();
    await guest.setCurrency('EUR');
    await seedGuestRows(db, (await guest.current())!);

    await signIn(space());
    await sync.drain();
    await _flush();

    expect(await db.outboxDao.pendingCount(), 0);
    for (final String table in SyncEngine.syncedTables.skip(1)) {
      final rows = await remote.pullSince(table, 'host', null);
      expect(rows, isNotEmpty, reason: table);
      for (final change in rows) {
        expect(change.row['created_by'], 'real', reason: table);
      }
    }
    expect(
      (await db.select(db.transactions).getSingle()).toRemoteJson()['id'],
      'tx',
    );
    await sync.stop();
  });
}
