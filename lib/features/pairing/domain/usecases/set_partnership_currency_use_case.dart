import 'package:injectable/injectable.dart';

import '../../../../core/session/current_partnership.dart';
import '../../../session/data/guest_space_service.dart';
import '../repositories/partnership_repository.dart';

/// Changes the couple's currency (see [PartnershipRepository.setCurrency])
/// and applies it to [CurrentPartnership] straight away, so every money
/// screen shows it without waiting for the realtime echo.
@injectable
class SetPartnershipCurrencyUseCase {
  const SetPartnershipCurrencyUseCase(
    this._repository,
    this._current,
    this._guest,
  );

  final PartnershipRepository _repository;
  final CurrentPartnership _current;
  final GuestSpaceService _guest;

  Future<void> call(String currency) async {
    if (_current.isGuest) {
      await _guest.setCurrency(currency);
    } else {
      await _repository.setCurrency(currency);
    }
    _current.updateCurrency(currency);
  }
}
