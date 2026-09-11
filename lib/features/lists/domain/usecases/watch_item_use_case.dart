import 'package:injectable/injectable.dart';

import '../entities/list_item.dart';
import '../repositories/lists_repository.dart';

@injectable
class WatchItemUseCase {
  const WatchItemUseCase(this._repository);

  final ListsRepository _repository;

  Stream<ListItem?> call(String itemId) => _repository.watchItem(itemId);
}
