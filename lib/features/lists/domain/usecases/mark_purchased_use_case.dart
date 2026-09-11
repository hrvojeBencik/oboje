import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class MarkPurchasedUseCase {
  const MarkPurchasedUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String itemId, {required bool purchased}) =>
      _repository.markPurchased(itemId, purchased: purchased);
}
