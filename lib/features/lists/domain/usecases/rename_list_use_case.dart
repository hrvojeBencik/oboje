import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class RenameListUseCase {
  const RenameListUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String listId, {required String name, String? icon}) =>
      _repository.renameList(listId, name: name, icon: icon);
}
