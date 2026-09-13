import 'package:injectable/injectable.dart';

import '../entities/month_summary.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchMonthSummaryUseCase {
  const WatchMonthSummaryUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<MonthSummary> call(DateTime month) =>
      _repository.watchMonthSummary(month);
}
