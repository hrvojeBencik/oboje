import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/sync/lifecycle_sync.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/core/util/currency_catalogue.dart';
import 'package:oboje_app/features/attachments/data/attachment_uploader.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/calendar/data/reminder_scheduler.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/finance/data/export_transactions_service.dart';
import 'package:oboje_app/features/finance/data/purchase_to_expense_bridge.dart';
import 'package:oboje_app/features/finance/data/recurring_materializer.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockPartnershipRepository extends Mock
    implements PartnershipRepository {}

class _MockSyncEngine extends Mock implements SyncEngine {}

class _MockAttachmentUploader extends Mock implements AttachmentUploader {}

class _MockLifecycleSync extends Mock implements LifecycleSync {}

class _MockRecurringMaterializer extends Mock
    implements RecurringMaterializer {}

class _MockPurchaseToExpenseBridge extends Mock
    implements PurchaseToExpenseBridge {}

class _MockReminderScheduler extends Mock implements ReminderScheduler {}

class _MockPhoneCalendarSync extends Mock implements PhoneCalendarSyncService {}

class _MockExports extends Mock implements ExportTransactionsService {}

/// Lets buffered stream events and the `await`s inside `SessionCubit`'s
/// handlers drain before we assert on `cubit.state` / verify mock calls.
Future<void> _flush() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _MockAuthRepository authRepository;
  late _MockProfileRepository profileRepository;
  late _MockPartnershipRepository partnershipRepository;
  late _MockSyncEngine syncEngine;
  late _MockAttachmentUploader attachmentUploader;
  late _MockLifecycleSync lifecycleSync;
  late _MockRecurringMaterializer recurringMaterializer;
  late _MockPurchaseToExpenseBridge purchaseToExpenseBridge;
  late _MockReminderScheduler reminderScheduler;
  late _MockPhoneCalendarSync phoneCalendarSync;
  late _MockExports exports;
  late CurrentPartnership currentPartnership;
  late AppDatabase db;
  late StreamController<AuthUser?> authController;
  late StreamController<Profile?> profileController;
  late StreamController<Partnership?> partnershipController;

  const user = AuthUser(id: 'u1', email: 'a@oboje.test');
  const profileNoName = Profile(userId: 'u1', displayName: '');
  const profileWithName = Profile(userId: 'u1', displayName: 'Mia');

  final Partnership pendingPartnership = Partnership(
    id: 'p1',
    user1Id: 'u1',
    inviteCode: 'K7M2QX',
    inviteExpiresAt: DateTime.utc(2026, 9, 12),
    status: PartnershipStatus.pending,
    currency: 'EUR',
  );
  final Partnership activePartnership = pendingPartnership.copyWith(
    status: PartnershipStatus.active,
    user2Id: 'u2',
    connectedAt: DateTime.utc(2026, 9, 13),
  );
  final Partnership archivedPartnership = activePartnership.copyWith(
    status: PartnershipStatus.archived,
    archivedAt: DateTime.utc(2026, 9, 14),
  );

  setUp(() {
    authRepository = _MockAuthRepository();
    profileRepository = _MockProfileRepository();
    partnershipRepository = _MockPartnershipRepository();
    syncEngine = _MockSyncEngine();
    attachmentUploader = _MockAttachmentUploader();
    lifecycleSync = _MockLifecycleSync();
    recurringMaterializer = _MockRecurringMaterializer();
    purchaseToExpenseBridge = _MockPurchaseToExpenseBridge();
    reminderScheduler = _MockReminderScheduler();
    phoneCalendarSync = _MockPhoneCalendarSync();
    exports = _MockExports();
    when(() => exports.pruneTempExports()).thenAnswer((_) async {});
    when(() => phoneCalendarSync.removeAll(signOut: any(named: 'signOut')))
        .thenAnswer((_) async {});
    currentPartnership = CurrentPartnership();
    db = AppDatabase.forTesting();

    authController = StreamController<AuthUser?>();
    profileController = StreamController<Profile?>();
    partnershipController = StreamController<Partnership?>();

    when(() => authRepository.authState)
        .thenAnswer((_) => authController.stream);
    when(() => profileRepository.watchUser(any()))
        .thenAnswer((_) => const Stream<Profile?>.empty());
    when(() => profileRepository.watchMine())
        .thenAnswer((_) => profileController.stream);
    when(() => partnershipRepository.watchCurrent())
        .thenAnswer((_) => partnershipController.stream);
    when(() => partnershipRepository.create(currency: any(named: 'currency')))
        .thenAnswer((_) async => pendingPartnership);
    when(() => syncEngine.start(any())).thenAnswer((_) async {});
    when(() => syncEngine.stop()).thenAnswer((_) async {});
    when(() => attachmentUploader.stop()).thenAnswer((_) async {});
    when(() => recurringMaterializer.run()).thenAnswer((_) async => 0);
    when(() => purchaseToExpenseBridge.start()).thenReturn(null);
    when(() => purchaseToExpenseBridge.close()).thenAnswer((_) async {});
    when(() => reminderScheduler.start()).thenReturn(null);
    when(() => reminderScheduler.stop()).thenAnswer((_) async {});
  });

  tearDown(() async {
    // Not every test subscribes to every controller (e.g. `needsProfile`
    // never listens to `partnershipController`), and a single-subscription
    // `StreamController`'s `close()` future only completes once its
    // stream has been listened to — otherwise it waits forever. These are
    // plain in-memory objects with nothing to leak, so just drop them.
    await db.close();
  });

  SessionCubit buildCubit() => SessionCubit(
    authRepository,
    profileRepository,
    partnershipRepository,
    syncEngine,
    db,
    currentPartnership,
    attachmentUploader,
    lifecycleSync,
    recurringMaterializer,
    purchaseToExpenseBridge,
    reminderScheduler,
    phoneCalendarSync,
    exports,
    GuestSpaceService(db, FakeRemoteStore(), MemoryHintStore(), SystemClock()),
  );

  test('initial state is loading', () {
    expect(buildCubit().state, const SessionState.loading());
  });

  test(
    'signed-out auth stream emits signedOut and wipes the local database',
    () async {
      await db
          .into(db.syncState)
          .insert(
            SyncStateCompanion.insert(
              targetTable: 'lists',
              lastPulledAt: Value(DateTime.utc(2026, 1, 1)),
            ),
          );

      final cubit = buildCubit();
      cubit.start();
      authController.add(null);
      await _flush();

      expect(cubit.state, const SessionState.signedOut());
      verify(() => syncEngine.stop()).called(1);
      verify(() => attachmentUploader.stop()).called(1);
      verify(() => lifecycleSync.stop()).called(1);
      verify(() => reminderScheduler.stop()).called(1);
      expect(await db.select(db.syncState).get(), isEmpty);
      expect(currentPartnership.isActive, isFalse);
    },
  );

  test('signing out prunes the exported CSV files before the wipe', () async {
    final List<String> order = <String>[];
    when(() => exports.pruneTempExports()).thenAnswer((_) async {
      order.add('prune:${(await db.select(db.syncState).get()).length}');
    });
    await db
        .into(db.syncState)
        .insert(SyncStateCompanion.insert(targetTable: 'lists'));

    final cubit = buildCubit();
    cubit.start();
    authController.add(null);
    await _flush();

    expect(order, <String>['prune:1']);
    expect(await db.select(db.syncState).get(), isEmpty);
  });

  test(
    'signing out removes the phone calendar copies before the wipe',
    () async {
      final List<String> order = <String>[];
      when(
        () => phoneCalendarSync.removeAll(signOut: any(named: 'signOut')),
      ).thenAnswer((Invocation i) async {
        order.add('removeAll:${i.namedArguments[#signOut]}');
        // The links are still there while the copies are removed.
        order.add('syncState:${(await db.select(db.syncState).get()).length}');
      });
      await db
          .into(db.syncState)
          .insert(SyncStateCompanion.insert(targetTable: 'lists'));

      final cubit = buildCubit();
      cubit.start();
      authController.add(null);
      await _flush();

      expect(order, <String>['removeAll:true', 'syncState:1']);
      expect(await db.select(db.syncState).get(), isEmpty);
    },
  );

  test('a phone calendar cleanup that hangs never blocks sign-out', () async {
    final Duration saved = SessionCubit.phoneCleanupTimeout;
    SessionCubit.phoneCleanupTimeout = const Duration(milliseconds: 10);
    addTearDown(() => SessionCubit.phoneCleanupTimeout = saved);
    when(() => phoneCalendarSync.removeAll(signOut: any(named: 'signOut')))
        .thenAnswer((_) => Completer<void>().future);

    final cubit = buildCubit();
    cubit.start();
    authController.add(null);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await _flush();

    expect(cubit.state, const SessionState.signedOut());
  });

  test('user with an empty display name emits needsProfile', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileNoName);
    await _flush();

    expect(cubit.state, const SessionState.needsProfile(user));
    verifyNever(() => partnershipRepository.watchCurrent());
  });

  test('refreshProfile re-reads getMine; once a name is set a user without a '
      'space gets a solo one and lands on the invite step', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileNoName);
    await _flush();
    expect(cubit.state, const SessionState.needsProfile(user));

    when(() => profileRepository.getMine())
        .thenAnswer((_) async => profileWithName);
    await cubit.refreshProfile();
    await _flush();
    partnershipController.add(null);
    await _flush();

    verify(() => profileRepository.getMine()).called(1);
    verify(() => partnershipRepository.create(currency: any(named: 'currency')))
        .called(1);
    expect(cubit.state, const SessionState.settingUp(user));

    // The partnership stream delivers the new solo space.
    partnershipController.add(pendingPartnership);
    await _flush();
    expect(cubit.state, SessionState.invite(user, pendingPartnership));
    verify(() => syncEngine.start('p1')).called(1);

    cubit.completeInviteStep();
    expect(cubit.state, SessionState.ready(user, pendingPartnership));
  });

  test('a user without any space gets one created in the currency of their '
      'region and no partnership is faked locally', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(null);
    await _flush();

    final String regional =
        currencyForRegion(PlatformDispatcher.instance.locale.countryCode) ??
        'EUR';
    verify(() => partnershipRepository.create(currency: regional)).called(1);
    expect(cubit.state, const SessionState.settingUp(user));
    expect(currentPartnership.isActive, isFalse);
    verifyNever(() => syncEngine.start(any()));
  });

  test('the local state alone never creates a space', () async {
    await db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: 'u1',
        displayName: 'Mia',
        updatedAt: DateTime.utc(2026, 9, 1),
      ),
    );
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    await _flush();

    verifyNever(
      () => partnershipRepository.create(currency: any(named: 'currency')),
    );
    expect(cubit.state, const SessionState.loading());
  });

  test('a space that cannot be created leaves the offline state and retries '
      'on demand', () async {
    when(() => partnershipRepository.create(currency: any(named: 'currency')))
        .thenThrow(const PairingFailure('offline'));
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(null);
    await _flush();

    expect(cubit.state, const SessionState.offline(user));
    expect(cubit.isOffline, isTrue);

    when(() => partnershipRepository.create(currency: any(named: 'currency')))
        .thenAnswer((_) async => pendingPartnership);
    when(() => profileRepository.getMine())
        .thenAnswer((_) async => profileWithName);
    cubit.retry();
    await _flush();
    verify(() => partnershipRepository.create(currency: any(named: 'currency')))
        .called(2);
  });

  test('already_has_partnership from create is not a failure: the stream '
      'delivers the space it found', () async {
    when(() => partnershipRepository.create(currency: any(named: 'currency')))
        .thenThrow(const PairingFailure('already_has_partnership'));
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(null);
    await _flush();

    expect(cubit.isOffline, isFalse);
    partnershipController.add(activePartnership);
    await _flush();
    expect(cubit.state, SessionState.ready(user, activePartnership));
  });

  test('a returning user with a pending partnership is ready as a solo user: '
      'sync runs, there is no partner and no invite step', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(pendingPartnership);
    await _flush();

    expect(cubit.state, SessionState.ready(user, pendingPartnership));
    expect((cubit.state as SessionReady).isSolo, isTrue);
    verify(() => syncEngine.start('p1')).called(1);
    verify(() => attachmentUploader.start()).called(1);
    verifyNever(
      () => partnershipRepository.create(currency: any(named: 'currency')),
    );
    expect(currentPartnership.partnershipId, 'p1');
    expect(currentPartnership.partnerId, isNull);
    expect(currentPartnership.isSolo, isTrue);
  });

  test('user with an active partnership emits ready and starts the sync engine '
      'exactly once even if the stream re-emits the same row', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(activePartnership);
    await _flush();
    partnershipController.add(activePartnership);
    await _flush();

    expect(cubit.state, SessionState.ready(user, activePartnership));
    expect((cubit.state as SessionReady).isSolo, isFalse);
    verify(() => syncEngine.start('p1')).called(1);
    verify(() => attachmentUploader.start()).called(1);
    verify(() => lifecycleSync.start()).called(1);
    verify(() => reminderScheduler.start()).called(1);
    // One hook each for `RecurringMaterializer` and `ReminderScheduler`.
    verify(() => lifecycleSync.addResumeHook(any())).called(2);
    // Once per `ready` emission, including the re-emitted duplicate.
    verify(() => recurringMaterializer.run()).called(2);
    expect(currentPartnership.isActive, isTrue);
    expect(currentPartnership.partnershipId, 'p1');
    expect(currentPartnership.userId, 'u1');
    expect(currentPartnership.partnerId, 'u2');
    expect(currentPartnership.isSolo, isFalse);
    expect(currentPartnership.currency, 'EUR');
    expect(currentPartnership.isUser1, isTrue);
  });

  test('the partner joining the solo space switches to paired without a '
      'restart of sync or a wipe of the local data', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(pendingPartnership);
    await _flush();
    expect(currentPartnership.isSolo, isTrue);
    await db.listsDao.upsertList(_listRow('l1', 'p1'));

    partnershipController.add(activePartnership);
    await _flush();

    expect(cubit.state, SessionState.ready(user, activePartnership));
    expect(currentPartnership.partnerId, 'u2');
    expect(currentPartnership.isSolo, isFalse);
    verify(() => syncEngine.start('p1')).called(1);
    verifyNever(() => syncEngine.stop());
    expect(await db.listsDao.getLists('p1'), hasLength(1));
    verify(() => profileRepository.watchUser('u2')).called(1);
  });

  test('the partner deleting their account turns the shared space into a '
      'solo one: no sign-out, no wipe, no restart of sync', () async {
    final cubit = buildCubit();
    final List<SessionState> states = <SessionState>[];
    cubit.stream.listen(states.add);
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(activePartnership);
    await _flush();
    expect(currentPartnership.partnerId, 'u2');
    await db.listsDao.upsertList(_listRow('l1', 'p1'));
    states.clear();

    // delete_account() on the server: same row, user2 gone, pending again,
    // with a fresh invite code.
    final Partnership kept = Partnership(
      id: 'p1',
      user1Id: 'u1',
      inviteCode: 'N3W0DE',
      inviteExpiresAt: DateTime.utc(2026, 12, 13),
      status: PartnershipStatus.pending,
      currency: 'EUR',
    );
    partnershipController.add(kept);
    await _flush();

    expect(cubit.state, SessionState.ready(user, kept));
    expect(states.whereType<SessionSignedOut>(), isEmpty);
    expect(states.whereType<SessionSettingUp>(), isEmpty);
    expect(currentPartnership.partnershipId, 'p1');
    expect(currentPartnership.partnerId, isNull);
    expect(currentPartnership.isSolo, isTrue);
    verify(() => syncEngine.start('p1')).called(1);
    verifyNever(() => syncEngine.stop());
    verifyNever(
      () => partnershipRepository.create(currency: any(named: 'currency')),
    );
    expect(await db.listsDao.getLists('p1'), hasLength(1));
  });

  test('the partner deleting their account while offline: the next remote '
      'read after a local shared state ends in the same solo space', () async {
    final cubit = buildCubit();
    // The shared space is mirrored locally from the last session.
    await db.partnershipDao.applyRemote(
      PartnershipRow(
        id: 'p1',
        user1Id: 'u1',
        user2Id: 'u2',
        inviteCode: 'K7M2QX',
        inviteExpiresAt: DateTime.utc(2026, 9, 12),
        status: PartnershipStatus.active,
        currency: 'EUR',
        createdAt: DateTime.utc(2026, 9, 1),
        updatedAt: DateTime.utc(2026, 9, 13),
      ),
    );
    await db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: 'u1',
        displayName: 'Mia',
        updatedAt: DateTime.utc(2026, 9, 1),
      ),
    );
    cubit.start();
    authController.add(user);
    await _flush();
    expect(cubit.state, isA<SessionReady>());
    expect((cubit.state as SessionReady).partnership.isSolo, isFalse);

    profileController.add(profileWithName);
    partnershipController.add(
      Partnership(
        id: 'p1',
        user1Id: 'u1',
        inviteCode: 'N3W0DE',
        inviteExpiresAt: DateTime.utc(2026, 12, 13),
        status: PartnershipStatus.pending,
        currency: 'EUR',
      ),
    );
    await _flush();

    expect((cubit.state as SessionReady).partnership.isSolo, isTrue);
    expect(currentPartnership.partnershipId, 'p1');
    expect(currentPartnership.isSolo, isTrue);
  });

  test('the inviter is counted when the partner joins', () async {
    final List<AnalyticsRecord> records = <AnalyticsRecord>[];
    Analytics.debugRecorder = records.add;
    addTearDown(() => Analytics.debugRecorder = null);
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(pendingPartnership);
    await _flush();
    partnershipController.add(activePartnership);
    await _flush();

    expect(
      records.where((AnalyticsRecord r) => r.type == 'pairing.connected'),
      hasLength(1),
    );
    expect(
      records.singleWhere((r) => r.type == 'pairing.connected').props,
      containsPair('role', 'inviter'),
    );
  });

  test('a new solo space is counted once', () async {
    final List<AnalyticsRecord> records = <AnalyticsRecord>[];
    Analytics.debugRecorder = records.add;
    addTearDown(() => Analytics.debugRecorder = null);
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(null);
    await _flush();

    expect(
      records.where((AnalyticsRecord r) => r.type == 'solo.started'),
      hasLength(1),
    );
  });

  test('an active partnership going archived stops sync and sets up a new '
      'solo space', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(activePartnership);
    await _flush();
    partnershipController.add(archivedPartnership);
    await _flush();

    expect(cubit.state, const SessionState.settingUp(user));
    verify(() => syncEngine.start('p1')).called(1);
    verify(() => syncEngine.stop()).called(1);
    verify(() => attachmentUploader.stop()).called(1);
    verify(() => lifecycleSync.stop()).called(1);
    verify(() => reminderScheduler.stop()).called(1);
    expect(currentPartnership.isActive, isFalse);
    verify(() => partnershipRepository.create(currency: any(named: 'currency')))
        .called(1);
  });

  test('moving to another partnership drops the local rows and pull '
      'timestamps of the old one and syncs the new one from scratch', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(pendingPartnership);
    await _flush();
    await db.listsDao.upsertList(_listRow('l1', 'p1'));
    await db.syncStateDao.setLastPulledAt('lists', DateTime.utc(2026, 9, 10));
    await db.outboxDao.enqueue(
      tableName: 'lists',
      rowId: 'l1',
      op: OutboxOp.upsert,
      payload: const <String, Object?>{'id': 'l1'},
    );

    final Partnership host = activePartnership.copyWith(
      id: 'p2',
      user1Id: 'u9',
      user2Id: 'u1',
    );
    partnershipController.add(host);
    await _flush();

    expect(cubit.state, SessionState.ready(user, host));
    expect(await db.listsDao.getLists('p1'), isEmpty);
    expect(await db.syncStateDao.lastPulledAt('lists'), isNull);
    expect(await db.outboxDao.pendingCount(), 0);
    expect(await db.syncStateDao.syncedPartnershipId(), 'p2');
    expect(await db.syncStateDao.ownerUserId(), 'u1');
    verifyInOrder([() => syncEngine.stop(), () => syncEngine.start('p2')]);
    // The old space's CSV exports go with its rows.
    verify(() => exports.pruneTempExports()).called(1);
  });

  test('local rows of a partnership the app no longer follows are dropped on '
      'the next start too', () async {
    await db.syncStateDao.setSyncedPartnershipId('old');
    await db.syncStateDao.setLastPulledAt('lists', DateTime.utc(2026, 9, 10));
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(activePartnership);
    await _flush();

    expect(await db.syncStateDao.lastPulledAt('lists'), isNull);
    expect(await db.syncStateDao.syncedPartnershipId(), 'p1');
  });

  test(
    'a ready session whose other id is user1 sets partnerId to user1',
    () async {
      final swapped = activePartnership.copyWith(user1Id: 'u2', user2Id: 'u1');
      final cubit = buildCubit();
      cubit.start();
      authController.add(user);
      profileController.add(profileWithName);
      partnershipController.add(swapped);
      await _flush();

      expect(cubit.state, SessionState.ready(user, swapped));
      expect(currentPartnership.partnerId, 'u2');
      expect(currentPartnership.isUser1, isFalse);
    },
  );
}

ListsCompanion _listRow(String id, String partnershipId) =>
    ListsCompanion.insert(
      id: id,
      partnershipId: partnershipId,
      createdBy: 'u1',
      createdAt: DateTime.utc(2026, 9, 1),
      updatedAt: DateTime.utc(2026, 9, 1),
      name: 'Groceries',
      type: ListType.simple,
      position: 0,
    );
