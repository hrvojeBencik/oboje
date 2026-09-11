import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class ReorderListsUseCase {
  const ReorderListsUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(List<String> orderedIds) =>
      _repository.reorderLists(orderedIds);
}
