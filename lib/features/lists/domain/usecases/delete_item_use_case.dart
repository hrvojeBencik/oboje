import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class DeleteItemUseCase {
  const DeleteItemUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String itemId) => _repository.deleteItem(itemId);
}
