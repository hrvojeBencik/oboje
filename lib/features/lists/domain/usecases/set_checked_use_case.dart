import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class SetCheckedUseCase {
  const SetCheckedUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String itemId, bool checked) =>
      _repository.setChecked(itemId, checked);
}
