import 'package:injectable/injectable.dart';

import '../../../../core/config/app_logger.dart';
import '../../data/apple_auth_api.dart';
import '../repositories/auth_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository, this._apple);

  final AuthRepository _repository;
  final AppleAuthApi _apple;

  /// Revokes the Sign in with Apple token (App Store guideline 5.1.1(v)),
  /// then deletes the account. Throws [AccountDeletionFailure] if the
  /// account was not deleted.
  ///
  /// No connection: fails as offline before anything is deleted. Apple or
  /// the function refusing never blocks the deletion; it is only logged.
  Future<void> call() async {
    try {
      await _apple.revoke();
    } on AppleAuthNetworkException {
      throw const AccountDeletionFailure(offline: true);
    } catch (error) {
      AppLogger.warn(
        'apple-auth revoke failed, deleting anyway',
        data: <String, Object?>{'error': error.runtimeType.toString()},
      );
    }
    await _repository.deleteAccount();
    Analytics.track(AnalyticsEvent.accountDeleted);
  }
}
