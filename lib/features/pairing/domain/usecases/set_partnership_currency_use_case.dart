import 'package:injectable/injectable.dart';

import '../../../../core/session/current_partnership.dart';
import '../repositories/partnership_repository.dart';

/// Changes the couple's currency (see [PartnershipRepository.setCurrency])
/// and applies it to [CurrentPartnership] straight away, so every money
/// screen shows it without waiting for the realtime echo.
@injectable
class SetPartnershipCurrencyUseCase {
  const SetPartnershipCurrencyUseCase(this._repository, this._current);

  final PartnershipRepository _repository;
  final CurrentPartnership _current;

  Future<void> call(String currency) async {
    await _repository.setCurrency(currency);
    _current.updateCurrency(currency);
  }
}
