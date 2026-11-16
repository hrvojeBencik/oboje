import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart'
    show CategoryKind, Payer, TransactionType;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../balance.dart';
import '../entities/category.dart';
import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';

/// Records one `settlement` transaction, dated today, for the whole
/// running balance (see `balance.dart`), paid by whichever partner owes,
/// so the balance is exactly zero afterwards. The balance is read at the
/// moment of the call, not taken from the screen, so a change made by
/// the partner a second earlier is included. Returns `null` (and records
/// nothing) when the balance is already zero. The settlement sits under
/// a system "Settle up" category, found by name or created on demand.
@injectable
class SettleUpUseCase {
  const SettleUpUseCase(this._repository, this._current, this._clock);

  final FinanceRepository _repository;
  final CurrentPartnership _current;
  final Clock _clock;

  static const String categoryName = 'Settle up';

  Future<Transaction?> call({String? note}) async {
    final RunningBalance balance = await _repository
        .watchRunningBalance()
        .first;
    if (balance.amount == 0) return null;
    final List<Category> categories = await _repository.watchCategories().first;
    Category? category;
    for (final Category c in categories) {
      if (c.name == categoryName) category = c;
    }
    category ??= await _repository.addCategory(
      name: categoryName,
      icon: 'wallet',
      color: '#7A6F68',
      kind: CategoryKind.expense,
    );
    final Payer me = _current.isUser1 ? Payer.user1 : Payer.user2;
    final Payer partner = _current.isUser1 ? Payer.user2 : Payer.user1;
    return _repository.addTransaction(
      amount: balance.amount.abs(),
      type: TransactionType.settlement,
      categoryId: category.id,
      paidBy: balance.amount > 0 ? partner : me,
      occurredOn: _clock.now(),
      note: note,
    );
  }
}
