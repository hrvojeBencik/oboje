import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class SendPasswordResetUseCase {
  const SendPasswordResetUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) => _repository.sendPasswordReset(email);
}
