import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/session/current_partnership.dart';
import '../../../pairing/domain/repositories/partnership_repository.dart';
import '../../../pairing/domain/usecases/set_partnership_currency_use_case.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../../core/analytics/analytics.dart';

/// Outcome of [ChangeCurrencyCubit.change].
enum ChangeCurrencyStatus { idle, working, changed, unchanged, offline, failed }

/// Changes the partnership currency. Needs the server, so while offline it
/// reports [ChangeCurrencyStatus.offline] without trying. Choosing the
/// currency already in use does nothing.
@injectable
class ChangeCurrencyCubit extends Cubit<ChangeCurrencyStatus> {
  ChangeCurrencyCubit(this._setCurrency, this._session, this._current)
    : super(ChangeCurrencyStatus.idle);

  final SetPartnershipCurrencyUseCase _setCurrency;
  final SessionCubit _session;
  final CurrentPartnership _current;

  /// Whether the device can't reach the server right now.
  bool get isOffline => _session.isOffline;

  Future<ChangeCurrencyStatus> change(String currency) async {
    if (state == ChangeCurrencyStatus.working) return state;
    if (currency == _current.currency) {
      return _finish(ChangeCurrencyStatus.unchanged);
    }
    if (_session.isOffline) return _finish(ChangeCurrencyStatus.offline);
    emit(ChangeCurrencyStatus.working);
    try {
      await _setCurrency(currency);
      Analytics.track(
        AnalyticsEvent.currencyChanged,
        props: <String, Object?>{'currency': currency},
      );
      return _finish(ChangeCurrencyStatus.changed);
    } on PairingFailure catch (failure) {
      return _finish(
        failure.code == 'offline'
            ? ChangeCurrencyStatus.offline
            : ChangeCurrencyStatus.failed,
      );
    } on Object {
      return _finish(ChangeCurrencyStatus.failed);
    }
  }

  ChangeCurrencyStatus _finish(ChangeCurrencyStatus status) {
    emit(status);
    return status;
  }
}
