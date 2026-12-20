import 'package:injectable/injectable.dart';

import '../../data/combine_latest.dart';
import '../entities/category.dart';
import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';
import '../spending_trends.dart';

/// Watches spending trends across [rangeMonths] calendar months ending at
/// [currentMonth] (inclusive) using a single bounded range query grouped in
/// Dart by local `(year, month)`.
@injectable
class WatchMonthlyTotalsUseCase {
  const WatchMonthlyTotalsUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<SpendingTrends> call({
    required DateTime currentMonth,
    required int rangeMonths,
    String? selectedCategoryId,
    DateTime? focusMonth,
  }) {
    final DateTime endMonth = DateTime(currentMonth.year, currentMonth.month);
    final DateTime startMonth = DateTime(
      endMonth.year,
      endMonth.month - rangeMonths + 1,
    );
    final DateTime endExclusive = DateTime(endMonth.year, endMonth.month + 1);
    return combineLatest(
      _repository.watchExpensesInRange(
        from: startMonth,
        toExclusive: endExclusive,
      ),
      _repository.watchCategories(),
      (List<Transaction> expenses, List<Category> categories) =>
          computeSpendingTrends(
            expenses: expenses,
            categories: categories,
            currentMonth: endMonth,
            rangeMonths: rangeMonths,
            selectedCategoryId: selectedCategoryId,
            focusMonth: focusMonth,
          ),
    );
  }
}
