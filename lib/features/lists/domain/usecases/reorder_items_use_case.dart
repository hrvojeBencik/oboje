import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class ReorderItemsUseCase {
  const ReorderItemsUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String listId, List<String> orderedIds) async {
    await _repository.reorderItems(listId, orderedIds);
    Analytics.track(AnalyticsEvent.itemsReordered);
  }
}
