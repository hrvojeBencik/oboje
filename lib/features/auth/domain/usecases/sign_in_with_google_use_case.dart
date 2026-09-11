import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';

@injectable
class SignInWithGoogleUseCase {
  const SignInWithGoogleUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signInWithGoogle();
}
