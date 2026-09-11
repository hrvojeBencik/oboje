import 'package:injectable/injectable.dart';

import '../entities/list_item.dart';
import '../repositories/lists_repository.dart';

@injectable
class WatchItemsUseCase {
  const WatchItemsUseCase(this._repository);

  final ListsRepository _repository;

  Stream<List<ListItem>> call(String listId) => _repository.watchItems(listId);
}
