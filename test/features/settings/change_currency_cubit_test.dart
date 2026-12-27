import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/features/pairing/domain/usecases/set_partnership_currency_use_case.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';
import 'package:oboje_app/features/settings/presentation/bloc/change_currency_cubit.dart';

class _MockSession extends Mock implements SessionCubit {}

class _MockGuestSpace extends Mock implements GuestSpaceService {}

void main() {
  late FakePartnershipRepository repository;
  late CurrentPartnership current;
  late _MockSession session;

  ChangeCurrencyCubit build() => ChangeCurrencyCubit(
    SetPartnershipCurrencyUseCase(repository, current, _MockGuestSpace()),
    session,
    current,
  );

  setUp(() async {
    repository = FakePartnershipRepository();
    await repository.join('ABC123');
    current = CurrentPartnership()
      ..set(
        partnershipId: 'test-partnership',
        userId: 'test-user',
        partnerId: 'other-user',
        currency: 'EUR',
      );
    session = _MockSession();
    when(() => session.isOffline).thenReturn(false);
  });

  blocTest<ChangeCurrencyCubit, ChangeCurrencyStatus>(
    'confirmed change sends only the new code and updates the current '
    'currency at once',
    build: build,
    act: (cubit) => cubit.change('USD'),
    expect: () => [ChangeCurrencyStatus.working, ChangeCurrencyStatus.changed],
    verify: (_) {
      expect(repository.setCurrencyCalls, ['USD']);
      expect(current.currency, 'USD');
    },
  );

  blocTest<ChangeCurrencyCubit, ChangeCurrencyStatus>(
    'the same currency is a no-op: no call, nothing changes',
    build: build,
    act: (cubit) => cubit.change('EUR'),
    expect: () => [ChangeCurrencyStatus.unchanged],
    verify: (_) {
      expect(repository.setCurrencyCalls, isEmpty);
      expect(current.currency, 'EUR');
    },
  );

  blocTest<ChangeCurrencyCubit, ChangeCurrencyStatus>(
    'offline: reports offline without calling the server',
    setUp: () => when(() => session.isOffline).thenReturn(true),
    build: build,
    act: (cubit) => cubit.change('USD'),
    expect: () => [ChangeCurrencyStatus.offline],
    verify: (_) {
      expect(repository.setCurrencyCalls, isEmpty);
      expect(current.currency, 'EUR');
    },
  );

  blocTest<ChangeCurrencyCubit, ChangeCurrencyStatus>(
    'a network failure maps to offline and keeps the old currency',
    setUp: () => repository.failWith = 'offline',
    build: build,
    act: (cubit) => cubit.change('USD'),
    expect: () => [ChangeCurrencyStatus.working, ChangeCurrencyStatus.offline],
    verify: (_) => expect(current.currency, 'EUR'),
  );

  blocTest<ChangeCurrencyCubit, ChangeCurrencyStatus>(
    'a server rejection maps to failed and keeps the old currency',
    setUp: () => repository.failWith = 'no_active_partnership',
    build: build,
    act: (cubit) => cubit.change('USD'),
    expect: () => [ChangeCurrencyStatus.working, ChangeCurrencyStatus.failed],
    verify: (_) => expect(current.currency, 'EUR'),
  );
}
