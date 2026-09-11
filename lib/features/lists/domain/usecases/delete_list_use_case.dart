import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class DeleteListUseCase {
  const DeleteListUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String listId) => _repository.deleteList(listId);
}
