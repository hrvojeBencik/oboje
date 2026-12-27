import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/sync/lifecycle_sync.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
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

  final Duration originalRemoteTimeout = SessionCubit.remoteTimeout;
  final Duration originalRetryInterval = SessionCubit.retryInterval;

  const AuthUser user = AuthUser(id: 'u1', email: 'a@oboje.test');
  const Profile profileWithName = Profile(userId: 'u1', displayName: 'Mia');
  final DateTime now = DateTime.utc(2026, 9, 1);

  final Partnership activePartnership = Partnership(
    id: 'p1',
    user1Id: 'u1',
    user2Id: 'u2',
    inviteCode: 'K7M2QX',
    inviteExpiresAt: DateTime.utc(2026, 9, 12),
    status: PartnershipStatus.active,
    currency: 'EUR',
    connectedAt: DateTime.utc(2026, 9, 13),
  );

  setUp(() {
    // Real (non-fake-async) Timers: shorten both so the tests that must
    // wait for them stay fast, without waiting anywhere near the 8s/15s
    // production defaults. `retryInterval` is kept well above
    // `remoteTimeout` so a test asserting the state right after the
    // timeout fires never races the periodic retry loop it also starts.
    SessionCubit.remoteTimeout = const Duration(milliseconds: 40);
    SessionCubit.retryInterval = const Duration(milliseconds: 300);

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
    // Safe default so an automatic retry probe firing mid-test (the
    // `remoteTimeout`/`retryInterval` are shortened for these tests, so
    // timing is tight) never trips over an unstubbed method; tests that
    // care about `getMine()`'s outcome override this.
    when(() => profileRepository.getMine()).thenAnswer((_) async => null);
    when(() => partnershipRepository.watchCurrent())
        .thenAnswer((_) => partnershipController.stream);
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
    SessionCubit.remoteTimeout = originalRemoteTimeout;
    SessionCubit.retryInterval = originalRetryInterval;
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

  test('profile + active partnership already mirrored in Drift emit ready '
      'within one pump, before the remote streams (which never emit) could '
      'possibly answer', () async {
    await db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: 'u1',
        displayName: 'Mia',
        avatarUrl: null,
        currentPartnershipId: 'p1',
        updatedAt: now,
      ),
    );
    await db.partnershipDao.applyRemote(
      PartnershipRow(
        id: 'p1',
        user1Id: 'u1',
        user2Id: 'u2',
        inviteCode: 'K7M2QX',
        inviteExpiresAt: DateTime.utc(2026, 9, 12),
        status: PartnershipStatus.active,
        currency: 'EUR',
        connectedAt: DateTime.utc(2026, 9, 13),
        archivedAt: null,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final cubit = buildCubit();
    final List<bool> offlineEvents = <bool>[];
    final StreamSubscription<bool> offlineSub = cubit.offline.listen(
      offlineEvents.add,
    );
    cubit.start();
    authController.add(user);
    // Note: profileController/partnershipController never emit anything
    // in this test — the local-derived state must not depend on them.
    await _flush();

    expect(cubit.state, SessionState.ready(user, activePartnership));
    verify(() => syncEngine.start('p1')).called(1);
    verify(() => attachmentUploader.start()).called(1);
    verify(() => lifecycleSync.start()).called(1);
    verify(() => reminderScheduler.start()).called(1);
    expect(currentPartnership.isActive, isTrue);
    expect(currentPartnership.partnershipId, 'p1');

    // The remote timeout still fires (nothing ever answered), but since
    // the state was already derived locally it must be *kept* — only
    // `offline` flips, per the "keep the local-derived state" contract.
    await Future<void>.delayed(
      SessionCubit.remoteTimeout + const Duration(milliseconds: 20),
    );
    expect(cubit.state, SessionState.ready(user, activePartnership));
    expect(offlineEvents, contains(true));

    await offlineSub.cancel();
    await cubit.close();
  });

  test('nothing local and a remote getMine that throws: loading, then '
      'offline(user) after remoteTimeout; retry() re-attempts and keeps '
      'retrying automatically every retryInterval', () async {
    int getMineCalls = 0;
    when(() => profileRepository.getMine()).thenAnswer((_) {
      getMineCalls++;
      throw Exception('socket error');
    });

    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    // profileController/partnershipController never emit: simulates the
    // `watchMine()` realtime stream hanging during a DNS outage.
    await _flush();

    expect(cubit.state, const SessionState.loading());
    expect(getMineCalls, 0);

    await Future<void>.delayed(
      SessionCubit.remoteTimeout + const Duration(milliseconds: 20),
    );
    await _flush();
    expect(cubit.state, const SessionState.offline(user));

    // Manual retry: calls `getMine()`, which still throws, so it stays
    // offline.
    cubit.retry();
    await _flush();
    expect(getMineCalls, greaterThanOrEqualTo(1));
    expect(cubit.state, const SessionState.offline(user));

    // The automatic retry loop keeps going on its own without any more
    // manual `retry()` calls.
    final int callsSoFar = getMineCalls;
    await Future<void>.delayed(
      SessionCubit.retryInterval + const Duration(milliseconds: 30),
    );
    await _flush();
    expect(getMineCalls, greaterThan(callsSoFar));
    expect(cubit.state, const SessionState.offline(user));

    await cubit.close();
  });

  test('a remote emission that arrives after the offline timeout advances the '
      'state and clears offline', () async {
    final cubit = buildCubit();
    final List<bool> offlineEvents = <bool>[];
    final StreamSubscription<bool> offlineSub = cubit.offline.listen(
      offlineEvents.add,
    );
    cubit.start();
    authController.add(user);
    await _flush();
    expect(cubit.state, const SessionState.loading());

    await Future<void>.delayed(
      SessionCubit.remoteTimeout + const Duration(milliseconds: 20),
    );
    await _flush();
    expect(cubit.state, const SessionState.offline(user));
    expect(offlineEvents.last, isTrue);

    // The profile stream (still subscribed the whole time) finally
    // answers.
    profileController.add(profileWithName);
    await _flush();
    partnershipController.add(activePartnership);
    await _flush();

    expect(cubit.state, SessionState.ready(user, activePartnership));
    expect(offlineEvents.last, isFalse);
    verify(() => syncEngine.start('p1')).called(1);

    await offlineSub.cancel();
    await cubit.close();
  });
}
