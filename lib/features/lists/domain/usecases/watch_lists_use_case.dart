import 'package:injectable/injectable.dart';

import '../entities/shopping_list.dart';
import '../repositories/lists_repository.dart';

@injectable
class WatchListsUseCase {
  const WatchListsUseCase(this._repository);

  final ListsRepository _repository;

  Stream<List<ShoppingList>> call() => _repository.watchLists();
}
