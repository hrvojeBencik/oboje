import 'package:injectable/injectable.dart';

import '../repositories/partnership_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DisconnectPartnershipUseCase {
  const DisconnectPartnershipUseCase(this._repository);

  final PartnershipRepository _repository;

  Future<void> call() async {
    await _repository.disconnect();
    Analytics.track(AnalyticsEvent.partnerDisconnected);
  }
}
