import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/pairing/domain/usecases/create_partnership_use_case.dart';
import 'package:oboje_app/features/pairing/domain/usecases/join_partnership_use_case.dart';
import 'package:oboje_app/features/pairing/presentation/bloc/pairing_cubit.dart';
import 'package:oboje_app/features/pairing/presentation/bloc/pairing_state.dart';

class _MockCreatePartnership extends Mock implements CreatePartnershipUseCase {}

class _MockJoinPartnership extends Mock implements JoinPartnershipUseCase {}

class _MockPartnershipRepository extends Mock
    implements PartnershipRepository {}

void main() {
  late AppDatabase db;
  late _MockCreatePartnership create;
  late _MockJoinPartnership join;
  late _MockPartnershipRepository repository;
  late CurrentPartnership current;
  late StreamController<Partnership?> watched;
  final DateTime now = DateTime.utc(2026, 11, 1);

  final Partnership pending = Partnership(
    id: 'p1',
    user1Id: 'me',
    inviteCode: 'K7M2QX',
    inviteExpiresAt: DateTime.utc(2030),
    status: PartnershipStatus.pending,
    currency: 'EUR',
  );

  Partnership active({required String user1, required String user2}) {
    return Partnership(
      id: 'p1',
      user1Id: user1,
      user2Id: user2,
      inviteCode: 'K7M2QX',
      inviteExpiresAt: DateTime.utc(2030),
      status: PartnershipStatus.active,
      currency: 'EUR',
      connectedAt: now,
    );
  }

  PairingCubit buildCubit() =>
      PairingCubit(create, join, repository, db, current);

  setUp(() async {
    PairingCubit.partnerNameWait = const Duration(milliseconds: 100);
    db = AppDatabase.forTesting();
    create = _MockCreatePartnership();
    join = _MockJoinPartnership();
    repository = _MockPartnershipRepository();
    current = CurrentPartnership();
    current.set(
      partnershipId: 'p1',
      userId: 'me',
      partnerId: 'ana',
      currency: 'EUR',
    );
    watched = StreamController<Partnership?>.broadcast();
    when(() => repository.watchCurrent()).thenAnswer((_) => watched.stream);
    await db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: 'ana',
        displayName: 'Ana Horvat',
        avatarUrl: null,
        currentPartnershipId: 'p1',
        updatedAt: now,
      ),
    );
  });

  tearDown(() async {
    await watched.close();
    await db.close();
  });

  group('PairingCubit connected moment', () {
    test(
      'the creator sees connected with the partner first name, once',
      () async {
        when(() => create(currency: 'EUR')).thenAnswer((_) async => pending);
        final PairingCubit cubit = buildCubit();
        final List<PairingState> emitted = <PairingState>[];
        final StreamSubscription<PairingState> sub = cubit.stream.listen(
          emitted.add,
        );

        await cubit.startGenerate('EUR');
        watched.add(pending);
        await Future<void>.delayed(const Duration(milliseconds: 150));
        watched.add(active(user1: 'me', user2: 'ana'));
        await Future<void>.delayed(const Duration(milliseconds: 150));
        watched.add(active(user1: 'me', user2: 'ana'));
        await Future<void>.delayed(const Duration(milliseconds: 150));

        expect(
          emitted.whereType<PairingConnected>().map((s) => s.partnerName),
          ['Ana'],
        );
        expect(cubit.state, const PairingState.connected(partnerName: 'Ana'));

        await sub.cancel();
        await cubit.close();
      },
    );

    test('the creator sees connected without a name when the partner profile '
        'is not known locally', () async {
      when(() => create(currency: 'EUR')).thenAnswer((_) async => pending);
      final PairingCubit cubit = buildCubit();

      await cubit.startGenerate('EUR');
      watched.add(active(user1: 'me', user2: 'bruno'));
      await Future<void>.delayed(const Duration(milliseconds: 250));

      expect(cubit.state, const PairingState.connected());
      await cubit.close();
    });

    test('the creator sees the partner name when their profile is mirrored '
        'just after the partnership turns active', () async {
      PairingCubit.partnerNameWait = const Duration(seconds: 2);
      when(() => create(currency: 'EUR')).thenAnswer((_) async => pending);
      final PairingCubit cubit = buildCubit();

      await cubit.startGenerate('EUR');
      watched.add(active(user1: 'me', user2: 'bruno'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await db.partnershipDao.applyRemoteProfile(
        ProfileRow(
          userId: 'bruno',
          displayName: 'Bruno Kovač',
          avatarUrl: null,
          currentPartnershipId: 'p1',
          updatedAt: now,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(cubit.state, const PairingState.connected(partnerName: 'Bruno'));
      await cubit.close();
    });

    test('the joiner never reaches connected: they leave through the session '
        'as before', () async {
      when(() => join('K7M2QX'))
          .thenAnswer((_) async => active(user1: 'ana', user2: 'me'));
      final PairingCubit cubit = buildCubit();
      cubit.startEnter();
      cubit.codeChanged('K7M2QX');
      final List<PairingState> emitted = <PairingState>[];
      final StreamSubscription<PairingState> sub = cubit.stream.listen(
        emitted.add,
      );

      await cubit.submitCode();
      watched.add(active(user1: 'ana', user2: 'me'));
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(emitted.whereType<PairingConnected>(), isEmpty);
      expect(cubit.state, isA<PairingEntering>());

      await sub.cancel();
      await cubit.close();
    });
  });
}
