import 'package:injectable/injectable.dart';

import '../entities/fund.dart';
import '../repositories/finance_repository.dart';

@injectable
class CreateFundUseCase {
  const CreateFundUseCase(this._repository);

  final FinanceRepository _repository;

  Future<Fund> call({
    required String name,
    required String icon,
    int? targetAmount,
    DateTime? deadline,
  }) => _repository.createFund(
    name: name,
    icon: icon,
    targetAmount: targetAmount,
    deadline: deadline,
  );
}
