import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class ReorderListsUseCase {
  const ReorderListsUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(List<String> orderedIds) async {
    await _repository.reorderLists(orderedIds);
    Analytics.track(AnalyticsEvent.listsReordered);
  }
}
