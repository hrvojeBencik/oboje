import 'dart:async';

import 'package:drift/drift.dart' show Value;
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
  late AppDatabase db;
  late StreamController<AuthUser?> authController;
  late SessionCubit cubit;

  const userA = AuthUser(id: 'a', email: 'a@oboje.test');
  const userB = AuthUser(id: 'b', email: 'b@oboje.test');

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
    db = AppDatabase.forTesting();
    authController = StreamController<AuthUser?>();

    when(() => authRepository.authState)
        .thenAnswer((_) => authController.stream);
    when(() => profileRepository.watchUser(any()))
        .thenAnswer((_) => const Stream<Profile?>.empty());
    when(() => profileRepository.watchMine())
        .thenAnswer((_) => StreamController<Profile?>().stream);
    when(() => partnershipRepository.watchCurrent())
        .thenAnswer((_) => StreamController<Partnership?>().stream);
    when(() => syncEngine.start(any())).thenAnswer((_) async {});
    when(() => syncEngine.stop()).thenAnswer((_) async {});
    when(() => attachmentUploader.stop()).thenAnswer((_) async {});
    when(() => recurringMaterializer.run()).thenAnswer((_) async => 0);
    when(() => purchaseToExpenseBridge.start()).thenReturn(null);
    when(() => purchaseToExpenseBridge.close()).thenAnswer((_) async {});
    when(() => reminderScheduler.start()).thenReturn(null);
    when(() => reminderScheduler.stop()).thenAnswer((_) async {});

    cubit = SessionCubit(
      authRepository,
      profileRepository,
      partnershipRepository,
      syncEngine,
      db,
      CurrentPartnership(),
      attachmentUploader,
      lifecycleSync,
      recurringMaterializer,
      purchaseToExpenseBridge,
      reminderScheduler,
      phoneCalendarSync,
      exports,
      GuestSpaceService(
        db,
        FakeRemoteStore(),
        MemoryHintStore(),
        SystemClock(),
      ),
    )..start();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> queueChange() => db.outboxDao.enqueue(
    tableName: 'lists',
    rowId: 'l1',
    op: OutboxOp.upsert,
    payload: {'id': 'l1'},
  );

  Future<void> markPulled() => db
      .into(db.syncState)
      .insert(
        SyncStateCompanion.insert(
          targetTable: 'lists',
          lastPulledAt: Value(DateTime.utc(2026, 1, 1)),
        ),
      );

  test('expiry with pending changes keeps local data and the outbox', () async {
    authController.add(userA);
    await _flush();
    await markPulled();
    await queueChange();

    authController.add(null);
    await _flush();

    expect(cubit.state, const SessionState.signedOut(canStartGuest: false));
    expect(await db.outboxDao.pendingCount(), 1);
    expect(await db.select(db.syncState).get(), isNotEmpty);
    verify(() => syncEngine.stop()).called(greaterThanOrEqualTo(1));
  });

  test('expiry with an empty outbox wipes local data', () async {
    authController.add(userA);
    await _flush();
    await markPulled();

    authController.add(null);
    await _flush();

    expect(await db.select(db.syncState).get(), isEmpty);
  });

  test('user-initiated sign-out wipes even with pending changes', () async {
    authController.add(userA);
    await _flush();
    await queueChange();

    cubit.markUserInitiatedSignOut();
    authController.add(null);
    await _flush();

    expect(await db.outboxDao.pendingCount(), 0);
    expect(await db.select(db.syncState).get(), isEmpty);
  });

  test('the user-initiated flag applies to one sign-out only', () async {
    authController.add(userA);
    await _flush();
    cubit.markUserInitiatedSignOut();
    authController.add(null);
    await _flush();

    authController.add(userA);
    await _flush();
    await queueChange();
    authController.add(null);
    await _flush();

    expect(await db.outboxDao.pendingCount(), 1);
  });

  test('same user signing in again keeps the retained outbox', () async {
    authController.add(userA);
    await _flush();
    await queueChange();
    authController.add(null);
    await _flush();

    authController.add(userA);
    await _flush();

    expect(await db.outboxDao.pendingCount(), 1);
  });

  test('a different user signing in wipes the retained data', () async {
    authController.add(userA);
    await _flush();
    await markPulled();
    await queueChange();
    authController.add(null);
    await _flush();
    expect(await db.outboxDao.pendingCount(), 1);

    authController.add(userB);
    await _flush();

    expect(await db.outboxDao.pendingCount(), 0);
    expect(
      await db.select(db.syncState).get(),
      everyElement(predicate<SyncStateRow>((r) => r.targetTable != 'lists')),
    );
    expect(await db.syncStateDao.ownerUserId(), 'b');
  });

  test('legacy data without a recorded owner is adopted, not wiped', () async {
    await queueChange();

    authController.add(userA);
    await _flush();

    expect(await db.outboxDao.pendingCount(), 1);
    expect(await db.syncStateDao.ownerUserId(), 'a');
  });
}
