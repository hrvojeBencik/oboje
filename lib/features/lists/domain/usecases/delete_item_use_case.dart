import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DeleteItemUseCase {
  const DeleteItemUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String itemId) async {
    await _repository.deleteItem(itemId);
    Analytics.track(AnalyticsEvent.itemDeleted);
  }
}
