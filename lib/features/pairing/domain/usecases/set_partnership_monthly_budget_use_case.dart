import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../session/data/guest_space_service.dart';
import '../repositories/partnership_repository.dart';

/// Sets or clears (`cents == null`) the couple's monthly spending limit (see
/// [PartnershipRepository.setMonthlyBudget]) and applies it to
/// [CurrentPartnership] straight away, so every money screen reflects it
/// without waiting for the realtime echo.
@injectable
class SetPartnershipMonthlyBudgetUseCase {
  const SetPartnershipMonthlyBudgetUseCase(
    this._repository,
    this._current,
    this._guest,
  );

  final PartnershipRepository _repository;
  final CurrentPartnership _current;
  final GuestSpaceService _guest;

  Future<void> call(int? cents) async {
    final int? previous = _current.monthlyBudgetCents;
    if (_current.isGuest) {
      await _guest.setMonthlyBudget(cents);
    } else {
      await _repository.setMonthlyBudget(cents);
    }
    _current.updateMonthlyBudgetCents(cents);
    final String action = cents == null
        ? 'cleared'
        : (previous == null ? 'set' : 'changed');
    Analytics.track(
      AnalyticsEvent.budgetMonthlySet,
      props: <String, Object?>{'action': action},
    );
  }
}
