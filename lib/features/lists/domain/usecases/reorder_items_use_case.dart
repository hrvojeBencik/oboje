import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class ReorderItemsUseCase {
  const ReorderItemsUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String listId, List<String> orderedIds) =>
      _repository.reorderItems(listId, orderedIds);
}
