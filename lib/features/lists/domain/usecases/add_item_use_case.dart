import 'package:injectable/injectable.dart';

import '../entities/list_item.dart';
import '../repositories/lists_repository.dart';

@injectable
class AddItemUseCase {
  const AddItemUseCase(this._repository);

  final ListsRepository _repository;

  Future<ListItem> call(String listId, String text) =>
      _repository.addItem(listId, text);
}
