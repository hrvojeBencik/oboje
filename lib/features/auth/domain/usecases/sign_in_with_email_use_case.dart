import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class SignInWithEmailUseCase {
  const SignInWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) =>
      _repository.signInWithEmail(email: email, password: password);
}
