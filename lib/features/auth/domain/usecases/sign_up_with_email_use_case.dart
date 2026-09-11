import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class SignUpWithEmailUseCase {
  const SignUpWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) =>
      _repository.signUpWithEmail(email: email, password: password);
}
