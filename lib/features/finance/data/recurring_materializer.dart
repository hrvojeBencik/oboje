import 'package:injectable/injectable.dart';

import '../../../core/util/clock.dart';
import '../domain/repositories/finance_repository.dart';

/// Runs recurring-rule materialization (spec §4.1): `SessionCubit` calls
/// [run] once the session becomes `ready` and registers it as a
/// `LifecycleSync` (../../../core/sync/lifecycle_sync.dart) resume hook,
/// so rules due while the app was backgrounded are also caught once it
/// comes back to the foreground.
@lazySingleton
class RecurringMaterializer {
  RecurringMaterializer(this._repository, this._clock);

  final FinanceRepository _repository;
  final Clock _clock;

  /// Materializes every rule due as of now. Returns the number of
  /// transactions inserted.
  Future<int> run() => _repository.materializeDueRules(_clock.now());
}
