import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/sync/lifecycle_sync.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/features/attachments/data/attachment_uploader.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/calendar/data/reminder_scheduler.dart';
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

  test('user with an empty display name emits needsProfile', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileNoName);
    await _flush();

    expect(cubit.state, const SessionState.needsProfile(user));
    verifyNever(() => partnershipRepository.watchCurrent());
  });

  test('refreshProfile re-reads getMine and advances needsProfile to '
      'needsPartner once a name is set', () async {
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
    partnershipController.add(pendingPartnership);
    await _flush();

    verify(() => profileRepository.getMine()).called(1);
    expect(cubit.state, SessionState.needsPartner(user, pendingPartnership));
  });

  test('user with a name and a pending partnership emits needsPartner(user, pending)', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(pendingPartnership);
    await _flush();

    expect(cubit.state, SessionState.needsPartner(user, pendingPartnership));
    verifyNever(() => syncEngine.start(any()));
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
    expect(currentPartnership.currency, 'EUR');
    expect(currentPartnership.isUser1, isTrue);
  });

  test('an active partnership going archived stops the sync engine and emits '
      'needsPartner(user, null)', () async {
    final cubit = buildCubit();
    cubit.start();
    authController.add(user);
    profileController.add(profileWithName);
    partnershipController.add(activePartnership);
    await _flush();
    partnershipController.add(archivedPartnership);
    await _flush();

    expect(cubit.state, const SessionState.needsPartner(user, null));
    verify(() => syncEngine.start('p1')).called(1);
    verify(() => syncEngine.stop()).called(1);
    verify(() => attachmentUploader.stop()).called(1);
    verify(() => lifecycleSync.stop()).called(1);
    verify(() => reminderScheduler.stop()).called(1);
    expect(currentPartnership.isActive, isFalse);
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
