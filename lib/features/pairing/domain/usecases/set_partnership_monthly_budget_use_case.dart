import 'package:injectable/injectable.dart';

import '../../../../core/session/current_partnership.dart';
import '../repositories/partnership_repository.dart';

/// Sets or clears (`cents == null`) the couple's monthly spending limit (see
/// [PartnershipRepository.setMonthlyBudget]) and applies it to
/// [CurrentPartnership] straight away, so every money screen reflects it
/// without waiting for the realtime echo.
@injectable
class SetPartnershipMonthlyBudgetUseCase {
  const SetPartnershipMonthlyBudgetUseCase(this._repository, this._current);

  final PartnershipRepository _repository;
  final CurrentPartnership _current;

  Future<void> call(int? cents) async {
    await _repository.setMonthlyBudget(cents);
    _current.updateMonthlyBudgetCents(cents);
  }
}
