import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../entities/shopping_list.dart';
import '../repositories/lists_repository.dart';

@injectable
class CreateListUseCase {
  const CreateListUseCase(this._repository);

  final ListsRepository _repository;

  /// Creates the list, then adds [items] (a template's, see
  /// `ListTemplate`) in order.
  Future<ShoppingList> call({
    required String name,
    String? icon,
    required ListType type,
    int? budgetMinor,
    List<String> items = const <String>[],
  }) async {
    final ShoppingList list = await _repository.createList(
      name: name,
      icon: icon,
      type: type,
      budgetMinor: budgetMinor,
    );
    for (final String item in items) {
      await _repository.addItem(list.id, item);
    }
    return list;
  }
}
