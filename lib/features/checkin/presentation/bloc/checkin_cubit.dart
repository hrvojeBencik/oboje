import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/util/clock.dart';
import '../../data/weekly_checkin_scheduler.dart';
import '../../domain/week_inputs_source.dart';
import '../../domain/week_summary.dart';

sealed class CheckinState {
  const CheckinState();
}

class CheckinLoading extends CheckinState {
  const CheckinLoading();
}

class CheckinReady extends CheckinState {
  const CheckinReady(this.summary);

  final WeekSummary summary;
}

class CheckinFailed extends CheckinState {
  const CheckinFailed();
}

/// Drives the weekly check-in flow: computes the [WeekSummary] once from the
/// local database, and records the week as finished when the user reaches the
/// last page.
@injectable
class CheckinCubit extends Cubit<CheckinState> {
  CheckinCubit(this._source, this._clock, this._scheduler)
    : super(const CheckinLoading());

  final WeekInputsSource _source;
  final Clock _clock;
  final WeeklyCheckinScheduler _scheduler;
  bool _completed = false;

  Future<void> load() async {
    emit(const CheckinLoading());
    try {
      final DateTime now = _clock.now();
      final WeekInputs inputs = await _source.load(now);
      if (isClosed) return;
      emit(CheckinReady(buildWeekSummary(inputs, now: now)));
    } on Object {
      if (!isClosed) emit(const CheckinFailed());
    }
  }

  /// The user reached the last page: the week is finished.
  Future<void> finish() async {
    final CheckinState current = state;
    if (current is! CheckinReady || _completed) return;
    _completed = true;
    await _scheduler.weekDone(current.summary.week.key, askPermission: true);
    Analytics.track(AnalyticsEvent.checkinCompleted);
  }
}
