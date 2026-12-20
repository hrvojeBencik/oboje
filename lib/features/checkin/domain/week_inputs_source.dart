import 'week_summary.dart';

/// Loads what the weekly check-in is computed from, once, for the week under
/// review at [now].
abstract interface class WeekInputsSource {
  Future<WeekInputs> load(DateTime now);
}
