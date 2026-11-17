import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../suggestions/item_suggestions.dart';

@injectable
class GetItemHistoryUseCase {
  const GetItemHistoryUseCase(this._repository);

  final ListsRepository _repository;

  Future<List<ItemHistoryEntry>> call() => _repository.itemHistory();
}
