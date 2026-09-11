import 'package:injectable/injectable.dart';

import '../entities/shopping_list.dart';
import '../repositories/lists_repository.dart';

@injectable
class WatchListUseCase {
  const WatchListUseCase(this._repository);

  final ListsRepository _repository;

  Stream<ShoppingList?> call(String listId) => _repository.watchList(listId);
}
