import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/auth/data/apple_auth_api.dart';
import 'package:twogether_app/features/auth/domain/entities/auth_user.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/auth/domain/usecases/delete_account_use_case.dart';

class _FakeApple implements AppleAuthApi {
  _FakeApple(this.log);

  final List<String> log;
  final List<String> storedCodes = <String>[];
  int storeFailures = 0;
  Object? revokeError;

  @override
  Future<void> store(String authorizationCode) async {
    storedCodes.add(authorizationCode);
    if (storeFailures > 0) {
      storeFailures--;
      throw const AppleAuthRemoteException(502);
    }
  }

  @override
  Future<void> revoke() async {
    log.add('revoke');
    if (revokeError != null) throw revokeError!;
  }
}

class _FakeRepo implements AuthRepository {
  _FakeRepo(this.log);

  final List<String> log;

  @override
  Future<void> deleteAccount() async => log.add('rpc');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());

  @override
  AuthUser? get currentUser => null;
}

void main() {
  group('storeAppleAuthorizationCode', () {
    test('sends the code', () async {
      final _FakeApple api = _FakeApple(<String>[]);
      await storeAppleAuthorizationCode(api, 'code-1');
      expect(api.storedCodes, <String>['code-1']);
    });

    test('retries once and never throws', () async {
      final _FakeApple api = _FakeApple(<String>[])..storeFailures = 5;
      await storeAppleAuthorizationCode(
        api,
        'code-1',
        retryDelay: Duration.zero,
      );
      expect(api.storedCodes.length, 2);
    });

    test('a retry that succeeds stops', () async {
      final _FakeApple api = _FakeApple(<String>[])..storeFailures = 1;
      await storeAppleAuthorizationCode(
        api,
        'code-1',
        retryDelay: Duration.zero,
      );
      expect(api.storedCodes.length, 2);
    });

    test('no code, no call', () async {
      final _FakeApple api = _FakeApple(<String>[]);
      await storeAppleAuthorizationCode(api, null);
      await storeAppleAuthorizationCode(api, '');
      expect(api.storedCodes, isEmpty);
    });
  });

  group('DeleteAccountUseCase', () {
    late List<String> log;
    late _FakeApple apple;
    late DeleteAccountUseCase useCase;

    setUp(() {
      log = <String>[];
      apple = _FakeApple(log);
      useCase = DeleteAccountUseCase(_FakeRepo(log), apple);
    });

    test('revokes before the delete_account RPC', () async {
      await useCase();
      expect(log, <String>['revoke', 'rpc']);
    });

    test('an Apple-side revoke failure still deletes', () async {
      apple.revokeError = const AppleAuthRemoteException(502);
      await useCase();
      expect(log, <String>['revoke', 'rpc']);
    });

    test('offline keeps the offline error and deletes nothing', () async {
      apple.revokeError = const AppleAuthNetworkException();
      await expectLater(
        useCase(),
        throwsA(
          isA<AccountDeletionFailure>().having(
            (f) => f.offline,
            'offline',
            true,
          ),
        ),
      );
      expect(log, <String>['revoke']);
    });
  });
}
