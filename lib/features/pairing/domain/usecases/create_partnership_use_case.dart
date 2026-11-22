import 'package:injectable/injectable.dart';

import '../entities/partnership.dart';
import '../repositories/partnership_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class CreatePartnershipUseCase {
  const CreatePartnershipUseCase(this._repository);

  final PartnershipRepository _repository;

  Future<Partnership> call({required String currency}) async {
    final Partnership result = await _repository.create(currency: currency);
    Analytics.track(AnalyticsEvent.pairingCodeCreated);
    return result;
  }
}
