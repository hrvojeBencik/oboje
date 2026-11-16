import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository);

  final AuthRepository _repository;

  /// Throws [AccountDeletionFailure] if the account was not deleted.
  Future<void> call() => _repository.deleteAccount();
}
