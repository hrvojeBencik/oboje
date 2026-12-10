import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/month_recap.dart';
import '../../domain/recap_gate.dart';

/// Drives the dismissible monthly recap card on Home: emits the previous
/// month's [MonthRecap] while eligible (days 1..7, non-empty, not yet seen),
/// or `null` otherwise.
@injectable
class RecapCardCubit extends Cubit<MonthRecap?> {
  RecapCardCubit(this._gate) : super(null);

  final RecapGate _gate;

  /// Evaluates eligibility and loads the recap if one should be offered.
  Future<void> load() async {
    final MonthRecap? recap = await _gate.pendingRecap();
    if (!isClosed) emit(recap);
  }

  /// Hides the card and records the month so it is not offered again.
  Future<void> dismiss() async {
    final MonthRecap? current = state;
    if (current == null) return;
    if (!isClosed) emit(null);
    await _gate.markSeen(current.month);
  }

  /// Called when the user finishes the recap story so the card does not
  /// return for the same month.
  Future<void> markFinished() => dismiss();
}
