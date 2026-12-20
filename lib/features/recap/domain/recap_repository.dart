import 'month_recap.dart';

/// Builds the recap of a month from the local data.
/// Implemented by [DriftRecapRepository](../data/drift_recap_repository.dart).
abstract class RecapRepository {
  /// The recap of the month containing [month], or `null` when there is no
  /// active partnership.
  Future<MonthRecap?> load(DateTime month);
}
