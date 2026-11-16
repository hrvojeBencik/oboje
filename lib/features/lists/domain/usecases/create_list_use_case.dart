import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../entities/shopping_list.dart';
import '../repositories/lists_repository.dart';

@injectable
class CreateListUseCase {
  const CreateListUseCase(this._repository);

  final ListsRepository _repository;

  Future<ShoppingList> call({
    required String name,
    String? icon,
    required ListType type,
    int? budgetMinor,
  }) => _repository.createList(
    name: name,
    icon: icon,
    type: type,
    budgetMinor: budgetMinor,
  );
}
