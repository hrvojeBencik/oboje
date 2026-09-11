import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class SignInWithAppleUseCase {
  const SignInWithAppleUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signInWithApple();
}
