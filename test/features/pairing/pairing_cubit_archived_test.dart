import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' hide test;
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_cubit.dart';
import 'package:twogether_app/features/pairing/presentation/bloc/pairing_state.dart';

/// `PairingCubit`'s one-shot archived-partnership check
/// (`_loadHasArchived`) against a real (in-memory) database, rather than
/// the plain mocks `pairing_cubit_test.dart` uses (which never populate
/// `CurrentPartnership.userId`, so that check short-circuits before ever
/// touching the database).
void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> insertArchivedPartnership(String userId) async {
    final AppDatabase db = getIt<AppDatabase>();
    final now = DateTime.utc(2026, 1, 1);
    await db.partnershipDao.upsert(
      PartnershipsCompanion.insert(
        id: 'p-old',
        user1Id: userId,
        user2Id: const Value('partner-old'),
        inviteCode: 'OLD123',
        inviteExpiresAt: now,
        status: PartnershipStatus.archived,
        currency: 'EUR',
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  test('hasArchived becomes true once the one-shot check finds an archived '
      'partnership for the current user', () async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'unused',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
    await insertArchivedPartnership('u1');

    final PairingCubit cubit = getIt<PairingCubit>();
    expect(cubit.hasArchived, isFalse);

    // The check is a real async DB read kicked off in the constructor;
    // flushing microtasks/timers lets it resolve before asserting.
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.hasArchived, isTrue);
    expect(cubit.state, const PairingState.choose(hasArchived: true));

    await cubit.close();
  });

  test('hasArchived stays false when there is no archived partnership for '
      'the current user', () async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'unused',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
    await insertArchivedPartnership('someone-else');

    final PairingCubit cubit = getIt<PairingCubit>();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.hasArchived, isFalse);
    expect(cubit.state, const PairingState.choose());

    await cubit.close();
  });
}
