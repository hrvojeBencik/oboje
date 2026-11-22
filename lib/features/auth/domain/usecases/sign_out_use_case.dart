import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class SignOutUseCase {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() async {
    await _repository.signOut();
    Analytics.track(AnalyticsEvent.authSignedOut);
  }
}
