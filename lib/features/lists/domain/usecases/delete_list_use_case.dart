import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DeleteListUseCase {
  const DeleteListUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String listId) async {
    await _repository.deleteList(listId);
    Analytics.track(AnalyticsEvent.listDeleted);
  }
}
